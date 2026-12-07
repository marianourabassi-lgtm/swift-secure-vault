import Foundation
import CryptoKit

public enum VaultError: Error, Equatable {
    case invalidKeyLength
    case corruptedPayload
}

public struct VaultEnvelope: Codable, Equatable {
    public let keyVersion: Int
    public let nonceBase64: String
    public let ciphertextBase64: String
    public let tagBase64: String

    public init(keyVersion: Int, nonceBase64: String, ciphertextBase64: String, tagBase64: String) {
        self.keyVersion = keyVersion
        self.nonceBase64 = nonceBase64
        self.ciphertextBase64 = ciphertextBase64
        self.tagBase64 = tagBase64
    }
}

public final class VaultEngine {
    private let symmetricKey: SymmetricKey
    private let keyVersion: Int

    public init(keyData: Data, keyVersion: Int = 1) throws {
        guard keyData.count == 32 else {
            throw VaultError.invalidKeyLength
        }
        self.symmetricKey = SymmetricKey(data: keyData)
        self.keyVersion = keyVersion
    }

    public func seal(plaintext: Data) throws -> VaultEnvelope {
        let sealedBox = try AES.GCM.seal(plaintext, using: symmetricKey)
        let nonceData = Data(sealedBox.nonce)

        return VaultEnvelope(
            keyVersion: keyVersion,
            nonceBase64: nonceData.base64EncodedString(),
            ciphertextBase64: sealedBox.ciphertext.base64EncodedString(),
            tagBase64: sealedBox.tag.base64EncodedString()
        )
    }

    public func open(envelope: VaultEnvelope) throws -> Data {
        guard
            let nonceData = Data(base64Encoded: envelope.nonceBase64),
            let ciphertext = Data(base64Encoded: envelope.ciphertextBase64),
            let tag = Data(base64Encoded: envelope.tagBase64)
        else {
            throw VaultError.corruptedPayload
        }

        do {
            let nonce = try AES.GCM.Nonce(data: nonceData)
            let box = try AES.GCM.SealedBox(nonce: nonce, ciphertext: ciphertext, tag: tag)
            return try AES.GCM.open(box, using: symmetricKey)
        } catch {
            throw VaultError.corruptedPayload
        }
    }
}
