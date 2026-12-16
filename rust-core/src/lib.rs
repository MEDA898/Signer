use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::fs::File;
use zip::ZipArchive;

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
pub extern "C" fn core_version() -> *mut c_char {
    CString::new("0.1.0").unwrap().into_raw()
}

#[no_mangle]
pub extern "C" fn free_string(s: *mut c_char) {
    if !s.is_null() {
        unsafe { let _ = CString::from_raw(s); }
    }
}
