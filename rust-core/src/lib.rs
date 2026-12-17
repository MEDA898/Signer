
use std::ffi::{c_char, CStr, CString};
use std::fs::File;
use std::io::Read;
use std::ptr;

use sha2::{Digest, Sha256};
use zip::ZipArchive;

fn make_string(value: String) -> *mut c_char {
    CString::new(value)
        .unwrap_or_else(|_| CString::new("Invalid string").unwrap())
        .into_raw()
}

#[no_mangle]
pub extern "C" fn core_version() -> *mut c_char {
    make_string("SigneX Rust Core 1.0".to_string())
}

#[no_mangle]
pub unsafe extern "C" fn free_string(value: *mut c_char) {
    if !value.is_null() {
        drop(CString::from_raw(value));
    }
}

#[no_mangle]
pub unsafe extern "C" fn sha256_file(
    path: *const c_char
) -> *mut c_char {
    if path.is_null() {
        return make_string("Invalid path".to_string());
    }

    let path = match CStr::from_ptr(path).to_str() {
        Ok(v) => v,
        Err(_) => return make_string("Invalid UTF-8 path".to_string()),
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
pub unsafe extern "C" fn is_valid_ipa(
    path: *const c_char
) -> bool {
    if path.is_null() {
        return false;
    }

    let path = match CStr::from_ptr(path).to_str() {
        Ok(v) => v,
        Err(_) => return false,
    };

    let file = match File::open(path) {
        Ok(v) => v,
        Err(_) => return false,
    };

    ZipArchive::new(file).is_ok()
}

#[no_mangle]
pub unsafe extern "C" fn is_valid_ipa_structure(
    path: *const c_char
) -> bool {
    if path.is_null() {
        return false;
    }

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

    let mut has_payload = false;
    let mut has_info = false;

    for i in 0..archive.len() {
        if let Ok(entry) = archive.by_index(i) {
            let name = entry.name();

            if name.starts_with("Payload/") {
                has_payload = true;
            }

            if name.ends_with(".app/Info.plist") {
                has_info = true;
            }
        }
    }

    has_payload && has_info
}

// Signing is deliberately not implemented here.
// This symbol is retained for Swift FFI compatibility.
#[no_mangle]
pub unsafe extern "C" fn sign_app_folder(
    _folder: *const c_char,
    _p12: *const c_char,
    _password: *const c_char,
    _prov: *const c_char,
    _bundle_id: *const c_char,
    err_buf: *mut c_char,
    err_len: i32,
) -> i32 {
    let message = b"Signing engine is not implemented\0";

    if !err_buf.is_null() && err_len > 0 {
        let count = message.len().min(err_len as usize);
        ptr::copy_nonoverlapping(
            message.as_ptr(),
            err_buf as *mut u8,
            count
        );
    }

    -100
}
