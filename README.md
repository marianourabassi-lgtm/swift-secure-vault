# swift-secure-vault

A Swift package built on Apple's **CryptoKit** providing authenticated `AES-GCM` encryption, versioned key envelopes (`VaultEnvelope`), and tamper detection for protecting sensitive local payloads across iOS and macOS.

## Package Structure

- **`Package.swift`**: Swift Package Manager manifest targeting iOS 16+ and macOS 13+.
- **`Sources/SwiftSecureVault/VaultEngine.swift`**: Implements 256-bit key validation, `AES-GCM` sealing/opening, and explicit `VaultError` handling.
- **`Tests/SwiftSecureVaultTests/VaultEngineTests.swift`**: Unit tests verifying round-trip decryption and integrity failure detection on tampered envelopes.

## Example

```swift
import Foundation
import SwiftSecureVault

let key = Data(repeating: 0x42, count: 32)
let vault = try VaultEngine(keyData: key, keyVersion: 1)
let envelope = try vault.seal(plaintext: Data("api-token".utf8))
let plain = try vault.open(envelope: envelope)
