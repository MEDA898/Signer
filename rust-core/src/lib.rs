

use std::ffi::{CStr, CString};
use std::fs::File;
use std::os::raw::c_char;
use std::path::Path;
use sha2::{Digest, Sha256};
use zip::ZipArchive;

fn make_string(value: String) -> *mut c_char {
    CString::new(value)
        .unwrap_or_else(|_| CString::new("Invalid string").unwrap())
        .into_raw()
}

#[no_mangle]
pub extern "C" fn core_version() -> *mut c_char {
    make_string("SigneX Rust Core 0.3.0".to_string())
}

#[no_mangle]
pub extern "C" fn free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        unsafe {
            drop(CString::from_raw(ptr));
        }
    }
}

#[no_mangle]
pub extern "C" fn sha256_file(path: *const c_char) -> *mut c_char {
    if path.is_null() {
        return make_string("Invalid path".to_string());
    }

    let path = unsafe { CStr::from_ptr(path) };
    let path = match path.to_str() {
        Ok(v) => v,
        Err(_) => return make_string("Invalid UTF-8 path".to_string()),
    };

    let mut file = match File::open(path) {
        Ok(v) => v,
        Err(e) => return make_string(e.to_string()),
    };

    let mut hasher = Sha256::new();

    if let Err(e) = std::io::copy(&mut file, &mut hasher) {
        return make_string(e.to_string());
    }

    make_string(format!("{:x}", hasher.finalize()))
}

#[no_mangle]
pub extern "C" fn is_valid_ipa(path: *const c_char) -> bool {
    if path.is_null() {
        return false;
    }

    let path = unsafe { CStr::from_ptr(path) };
    let path = match path.to_str() {
        Ok(v) => v,
        Err(_) => return false,
    };

    if !Path::new(path).is_file() {
        return false;
    }

    let file = match File::open(path) {
        Ok(v) => v,
        Err(_) => return false,
    };

    ZipArchive::new(file).is_ok()
}

#[no_mangle]
pub extern "C" fn is_valid_ipa_structure(path: *const c_char) -> bool {
    if path.is_null() {
        return false;
    }

    let path = unsafe { CStr::from_ptr(path) };
    let path = match path.to_str() {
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
        let entry = match archive.by_index(i) {
            Ok(v) => v,
            Err(_) => return false,
        };

        let name = entry.name();

        if name.starts_with("Payload/") && name.ends_with(".app/") {
            has_payload = true;
        }

        if name.starts_with("Payload/") && name.ends_with("Info.plist") {
            has_info = true;
        }
    }

    has_payload && has_info
}
