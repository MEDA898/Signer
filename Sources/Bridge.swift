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
