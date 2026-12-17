use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::fs::File;
use std::io::Read;
use zip::ZipArchive;
use sha2::{Sha256, Digest};

#[no_mangle]
pub extern "C" fn is_valid_ipa(path: *const c_char) -> bool {
    let c_str = unsafe { CStr::from_ptr(path) };
    let path_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return false,
    };
    match File::open(path_str) {
        Ok(f) => ZipArchive::new(f).is_ok(),
        Err(_) => false,
    }
}

/// Проверяет, что внутри IPA есть Payload/*.app/Info.plist
#[no_mangle]
pub extern "C" fn is_valid_ipa_structure(path: *const c_char) -> bool {
    let c_str = unsafe { CStr::from_ptr(path) };
    let path_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return false,
    };
    let file = match File::open(path_str) {
        Ok(f) => f,
        Err(_) => return false,
    };
    let mut archive = match ZipArchive::new(file) {
        Ok(a) => a,
        Err(_) => return false,
    };
    let mut found_info = false;
    for i in 0..archive.len() {
        if let Ok(file) = archive.by_index(i) {
            let name = file.name();
            if name.starts_with("Payload/") && name.ends_with(".app/Info.plist") {
                found_info = true;
                break;
            }
        }
    }
    found_info
}

/// Хеш файла (SHA-256) в hex — для проверки сертификата
#[no_mangle]
pub extern "C" fn sha256_file(path: *const c_char) -> *mut c_char {
    let c_str = unsafe { CStr::from_ptr(path) };
    let path_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return CString::new("").unwrap().into_raw(),
    };
    let mut file = match File::open(path_str) {
        Ok(f) => f,
        Err(_) => return CString::new("").unwrap().into_raw(),
    };
    let mut hasher = Sha256::new();
    let mut buffer = [0u8; 8192];
    loop {
        let n = match file.read(&mut buffer) {
            Ok(0) => break,
            Ok(n) => n,
            Err(_) => break,
        };
        hasher.update(&buffer[..n]);
    }
    let result = hasher.finalize();
    let hex: String = result.iter().map(|b| format!("{:02x}", b)).collect();
    CString::new(hex).unwrap().into_raw()
}

#[no_mangle]
pub extern "C" fn core_version() -> *mut c_char {
    CString::new("0.2.0").unwrap().into_raw()
}

#[no_mangle]
pub extern "C" fn free_string(s: *mut c_char) {
    if !s.is_null() {
        unsafe { let _ = CString::from_raw(s); }
    }
}
