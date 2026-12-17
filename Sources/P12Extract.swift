import Foundation
import Security

struct P12Parts {
    let certDER: Data
    let keyPKCS8: Data
}

private func p12Error(_ message: String) -> NSError {
    NSError(domain: "SigneX", code: 10, userInfo: [NSLocalizedDescriptionKey: message])
}

private func derLength(_ n: Int) -> [UInt8] {
    if n < 128 { return [UInt8(n)] }
    var bytes: [UInt8] = []
    var v = n
    while v > 0 { bytes.insert(UInt8(v & 0xff), at: 0); v >>= 8 }
    return [0x80 | UInt8(bytes.count)] + bytes
}

private func derWrap(_ tag: UInt8, _ content: [UInt8]) -> [UInt8] {
    [tag] + derLength(content.count) + content
}

// iOS отдаёт RSA-ключ в формате PKCS#1, Rust ждёт PKCS#8
private func pkcs1ToPKCS8(_ pkcs1: Data) -> Data {
    let version: [UInt8] = [0x02, 0x01, 0x00]
    let algo: [UInt8] = derWrap(0x30, [0x06, 0x09, 0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x01, 0x05, 0x00])
    let octet = derWrap(0x04, [UInt8](pkcs1))
    return Data(derWrap(0x30, version + algo + octet))
}

func extractP12(path: String, password: String) throws -> P12Parts {
    guard let data = FileManager.default.contents(atPath: path) else {
        throw p12Error("Файл .p12 не читается")
    }
    var items: CFArray?
    let options = [kSecImportExportPassphrase as String: password] as CFDictionary
    let status = SecPKCS12Import(data as CFData, options, &items)
    guard status == errSecSuccess,
          let arr = items as? [[String: Any]],
          let first = arr.first,
          let idRef = first[kSecImportItemIdentity as String] else {
        throw p12Error("iOS не открыл .p12, код \(status)")
    }
    let identity = idRef as! SecIdentity

    var certRef: SecCertificate?
    SecIdentityCopyCertificate(identity, &certRef)
    var keyRef: SecKey?
    SecIdentityCopyPrivateKey(identity, &keyRef)
    guard let cert = certRef, let key = keyRef else {
        throw p12Error("В .p12 нет сертификата или ключа")
    }

    var cfError: Unmanaged<CFError>?
    guard let keyData = SecKeyCopyExternalRepresentation(key, &cfError) as Data? else {
        throw p12Error("Не удалось получить ключ из .p12")
    }
    let certData = SecCertificateCopyData(cert) as Data
    return P12Parts(certDER: certData, keyPKCS8: pkcs1ToPKCS8(keyData))
}
