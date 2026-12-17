use std::ffi::{c_char, CStr, CString};
use std::fs::{self, File};
use std::io::Read;
use std::path::Path;

use apple_codesign::{SettingsScope, SigningSettings, UnifiedSigner};
use sha2::{Digest, Sha256};
use x509_certificate::signing::InMemorySigningKeyPair;
use x509_certificate::CapturedX509Certificate;
use zip::ZipArchive;

fn make_string(value: String) -> *mut c_char {
    CString::new(value)
        .unwrap_or_else(|_| CString::new("Error").unwrap())
        .into_raw()
}

unsafe fn cstr(p: *const c_char) -> Option<String> {
    if p.is_null() {
        return None;
    }
    CStr::from_ptr(p).to_str().ok().map(|s| s.to_string())
}

fn find(hay: &[u8], needle: &[u8]) -> Option<usize> {
    hay.windows(needle.len()).position(|w| w == needle)
}

#[no_mangle]
pub extern "C" fn core_version() -> *mut c_char {
    make_string("SigneX Rust Core 0.4".into())
}

#[no_mangle]
pub unsafe extern "C" fn free_string(s: *mut c_char) {
    if !s.is_null() {
        drop(CString::from_raw(s));
    }
}

#[no_mangle]
pub unsafe extern "C" fn sha256_file(path: *const c_char) -> *mut c_char {
    let path = match cstr(path) {
        Some(p) => p,
        None => return make_string(String::new()),
    };
    let mut file = match File::open(&path) {
        Ok(f) => f,
        Err(_) => return make_string(String::new()),
    };
    let mut hasher = Sha256::new();
    let mut buf = [0u8; 8192];
    loop {
        match file.read(&mut buf) {
            Ok(0) => break,
            Ok(n) => hasher.update(&buf[..n]),
            Err(_) => return make_string(String::new()),
        }
    }
    let hex: String = hasher.finalize().iter().map(|b| format!("{:02x}", b)).collect();
    make_string(hex)
}

#[no_mangle]
pub unsafe extern "C" fn is_valid_ipa(path: *const c_char) -> bool {
    let path = match cstr(path) {
        Some(p) => p,
        None => return false,
    };
    File::open(path).ok().and_then(|f| ZipArchive::new(f).ok()).is_some()
}

#[no_mangle]
pub unsafe extern "C" fn is_valid_ipa_structure(path: *const c_char) -> bool {
    let path = match cstr(path) {
        Some(p) => p,
        None => return false,
    };
    let file = match File::open(path) {
        Ok(f) => f,
        Err(_) => return false,
    };
    let mut archive = match ZipArchive::new(file) {
        Ok(a) => a,
        Err(_) => return false,
    };
    let (mut payload, mut info) = (false, false);
    for i in 0..archive.len() {
        if let Ok(entry) = archive.by_index(i) {
            if entry.name().starts_with("Payload/") {
                payload = true;
            }
            if entry.name().ends_with(".app/Info.plist") {
                info = true;
            }
        }
    }
    payload && info
}

fn profile_entitlements_xml(profile: &[u8]) -> Result<String, String> {
    let start = find(profile, b"<?xml").ok_or("В профиле не найден plist")?;
    let end = find(profile, b"</plist>").ok_or("В профиле не найден конец plist")? + "</plist>".len();
    let value = plist::Value::from_reader_xml(&profile[start..end])
        .map_err(|e| format!("Не удалось разобрать профиль: {e}"))?;
    let dict = value.as_dictionary().ok_or("Профиль: корень не словарь")?;
    let ent = dict
        .get("Entitlements")
        .and_then(|v| v.as_dictionary())
        .ok_or("В профиле нет Entitlements")?;
    let mut out = Vec::new();
    plist::to_writer_xml(&mut out, &plist::Value::Dictionary(ent.clone()))
        .map_err(|e| format!("Entitlements: {e}"))?;
    String::from_utf8(out).map_err(|e| e.to_string())
}

fn sign_der_impl(app: &str, cert_path: &str, key_path: &str, prov: &str) -> Result<(), String> {
    let app_path = Path::new(app);
    if !app_path.is_dir() {
        return Err(format!("Нет папки приложения: {app}"));
    }

    let cert_der = fs::read(cert_path).map_err(|e| format!("Сертификат не читается: {e}"))?;
    let key_der = fs::read(key_path).map_err(|e| format!("Ключ не читается: {e}"))?;
    let cert = CapturedX509Certificate::from_der(cert_der)
        .map_err(|e| format!("Сертификат не разобран: {e}"))?;
    let key = InMemorySigningKeyPair::from_pkcs8_der(&key_der)
        .map_err(|e| format!("Ключ не разобран: {e}"))?;

    let prov_data = fs::read(prov).map_err(|e| format!("Не прочитать профиль: {e}"))?;
    let entitlements = profile_entitlements_xml(&prov_data)?;
    fs::write(app_path.join("embedded.mobileprovision"), &prov_data)
        .map_err(|e| format!("embedded.mobileprovision: {e}"))?;

    let mut settings = SigningSettings::default();
    settings.set_signing_key(&key, cert);
    settings.chain_apple_certificates();
    settings.set_team_id_from_signing_certificate();
    settings
        .set_entitlements_xml(SettingsScope::Main, entitlements)
        .map_err(|e| format!("Entitlements: {e}"))?;

    let out_path = app_path.with_extension("app.signed");
    if out_path.exists() {
        let _ = fs::remove_dir_all(&out_path);
    }
    UnifiedSigner::new(settings)
        .sign_path(app_path, &out_path)
        .map_err(|e| format!("Ошибка подписи: {e}"))?;

    fs::remove_dir_all(app_path).map_err(|e| format!("Очистка: {e}"))?;
    fs::rename(&out_path, app_path).map_err(|e| format!("Замена: {e}"))?;
    Ok(())
}

#[no_mangle]
pub unsafe extern "C" fn sign_app_folder_der(
    folder: *const c_char,
    cert_der: *const c_char,
    key_der: *const c_char,
    prov: *const c_char,
    _bundle_id: *const c_char,
    err_buf: *mut c_char,
    err_len: i32,
) -> i32 {
    let args = (cstr(folder), cstr(cert_der), cstr(key_der), cstr(prov));
    let result = match args {
        (Some(f), Some(c), Some(k), Some(p)) => sign_der_impl(&f, &c, &k, &p),
        _ => Err("Неверные аргументы".to_string()),
    };
    match result {
        Ok(()) => 0,
        Err(msg) => {
            if !err_buf.is_null() && err_len > 0 {
                let bytes = msg.as_bytes();
                let n = bytes.len().min(err_len as usize - 1);
                std::ptr::copy_nonoverlapping(bytes.as_ptr(), err_buf as *mut u8, n);
                *err_buf.add(n) = 0;
            }
            -1
        }
    }
}
