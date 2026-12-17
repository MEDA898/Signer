
use std::ffi::{c_char, CStr, CString};
use std::fs::File;
use std::io::Read;
use std::ptr;
use sha2::{Digest, Sha256};
use zip::ZipArchive;

fn make_string(value: String) -> *mut c_char {
    CString::new(value)
        .unwrap_or_else(|_| CString::new("Error").unwrap())
        .into_raw()
}

#[no_mangle]
pub extern "C" fn core_version() -> *mut c_char {
    make_string("SigneX Rust Core 1.0".into())
}

#[no_mangle]
pub unsafe extern "C" fn free_string(s: *mut c_char) {
    if !s.is_null() {
        drop(CString::from_raw(s));
    }
}

#[no_mangle]
pub unsafe extern "C" fn sha256_file(path: *const c_char) -> *mut c_char {
    if path.is_null() {
        return make_string("Invalid path".into());
    }

    let path = match CStr::from_ptr(path).to_str() {
        Ok(v) => v,
        Err(_) => return make_string("Invalid UTF-8".into()),
    };

    let mut file = match File::open(path) {
        Ok(v) => v,
        Err(e) => return make_string(e.to_string()),
    };

    let mut hasher = Sha256::new();
    let mut buffer = [0u8; 8192];

    loop {
        match file.read(&mut buffer) {
            Ok(0) => break,
            Ok(n) => hasher.update(&buffer[..n]),
            Err(e) => return make_string(e.to_string()),
        }
    }

    make_string(format!("{:x}", hasher.finalize()))
}

#[no_mangle]
pub unsafe extern "C" fn is_valid_ipa(path: *const c_char) -> bool {
    if path.is_null() { return false; }
    let path = match CStr::from_ptr(path).to_str() {
        Ok(v) => v,
        Err(_) => return false,
    };
    File::open(path)
        .ok()
        .and_then(|f| ZipArchive::new(f).ok())
        .is_some()
}

#[no_mangle]
pub unsafe extern "C" fn is_valid_ipa_structure(path: *const c_char) -> bool {
    if path.is_null() { return false; }
    let path = match CStr::from_ptr(path).to_str() {
        Ok(v) => v,
        Err(_) => return false,
    };

    let file = match File::open(path) {
        Ok(v) => v,
        Err(_) => return false,
    };

    let mut archive = match ZipArchive::new(file) {
        Ok(v) => v,
        Err(_) => return false,
    };

    let mut payload = false;
    let mut info = false;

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
