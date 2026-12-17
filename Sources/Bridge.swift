import Foundation

@_silgen_name("is_valid_ipa")
func is_valid_ipa(_ path: UnsafePointer<CChar>) -> Bool

@_silgen_name("is_valid_ipa_structure")
func is_valid_ipa_structure(_ path: UnsafePointer<CChar>) -> Bool

@_silgen_name("sha256_file")
func sha256_file(_ path: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@_silgen_name("core_version")
func core_version() -> UnsafeMutablePointer<CChar>?

@_silgen_name("free_string")
func free_string(_ s: UnsafeMutablePointer<CChar>?)

@_silgen_name("sign_app_folder_der")
func sign_app_folder_der(
    _ folder: UnsafePointer<CChar>,
    _ certDer: UnsafePointer<CChar>,
    _ keyDer: UnsafePointer<CChar>,
    _ prov: UnsafePointer<CChar>,
    _ bundleID: UnsafePointer<CChar>,
    _ errBuf: UnsafeMutablePointer<CChar>,
    _ errLen: Int32
) -> Int32
