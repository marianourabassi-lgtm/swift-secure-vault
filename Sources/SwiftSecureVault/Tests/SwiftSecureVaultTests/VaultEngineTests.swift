import XCTest
@testable import SwiftSecureVault

final class VaultEngineTests: XCTestCase {
    func testSealAndOpenRoundTrip() throws {
        let key = Data(repeating: 0x42, count: 32)
        let vault = try VaultEngine(keyData: key, keyVersion: 2)
        let secret = Data("confidential-payload".utf8)

        let envelope = try vault.seal(plaintext: secret)
        XCTAssertEqual(envelope.keyVersion, 2)

        let decrypted = try vault.open(envelope: envelope)
        XCTAssertEqual(decrypted, secret)
    }

    func testTamperedCiphertextThrowsCorruptedPayload() throws {
        let key = Data(repeating: 0x11, count: 32)
        let vault = try VaultEngine(keyData: key)
        var envelope = try vault.seal(plaintext: Data("sensitive".utf8))
        envelope = VaultEnvelope(
            keyVersion: envelope.keyVersion,
            nonceBase64: envelope.nonceBase64,
            ciphertextBase64: "AAAA",
            tagBase64: envelope.tagBase64
        )

        XCTAssertThrowsError(try vault.open(envelope: envelope)) { error in
            XCTAssertEqual(error as? VaultError, .corruptedPayload)
        }
    }
}
