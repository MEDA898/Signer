
import Foundation
import ZSign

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

func sign_app_folder(
    _ folder: UnsafePointer<CChar>,
    _ p12: UnsafePointer<CChar>,
    _ password: UnsafePointer<CChar>,
    _ prov: UnsafePointer<CChar>,
    _ bundleID: UnsafePointer<CChar>,
    _ errBuf: UnsafeMutablePointer<CChar>,
    _ errLen: Int32
) -> Int32 {

    let folderPath = String(cString: folder)
    let p12Path = String(cString: p12)
    let passwordValue = String(cString: password)
    let profilePath = String(cString: prov)

    let result = zsign(
        folderPath,
        p12Path,
        p12Path,
        profilePath,
        passwordValue
    )

    if result == 0 {
        return 0
    }

    let message = "ZSign failed with code \(result)"
    let bytes = Array(message.utf8) + [0]

    if errLen > 0 {
        let count = min(bytes.count, Int(errLen))
        for index in 0..<count {
            errBuf[index] = CChar(bitPattern: bytes[index])
        }
    }

    return Int32(result)
}
