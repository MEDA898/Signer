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
    for i in 0..archive.len() {
        if let Ok(file) = archive.by_index(i) {
            let name = file.name();
            if name.starts_with("Payload/") && name.ends_with(".app/Info.plist") {
                return true;
            }
        }
    }
    false
}

#[no_mangle]
pub extern "C" fn sha256_file(path
