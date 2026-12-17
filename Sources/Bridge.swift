import Foundation

@_silgen_name("is_valid_ipa")
func is_valid_ipa(_ path: UnsafePointer<CChar>) -> Bool

@_silgen_name("is_valid_ipa_structure")
func is_valid_ipa_structure(_ path: UnsafePointer<CChar>) -> Bool

@_silgen_name("sha256_file")
func sha256_file(_ path: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@_silgen_name("sign_app_folder")
func sign_app_folder(
    _ folder: UnsafePointer<CChar>,
    _ p12: UnsafePointer<CChar>,
    _ password: UnsafePointer<CChar>,
    _ prov: UnsafePointer<CChar>,
    _ bundle_id: UnsafePointer<CChar>,
    _ err_buf: UnsafeMutablePointer<CChar>,
    _ err_len: Int32
) -> Int32

@_silgen_name("core_version")
func core_version() -> UnsafeMutablePointer<CChar>?

@_silgen_name("free_string")
func free_string(_ s: UnsafeMutablePointer<CChar>?)
