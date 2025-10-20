import Foundation
import Security

/// Helper for secure Keychain operations
class KeychainHelper {

    enum KeychainKey: String {
        case accessToken = "com.inyourface.accessToken"
        case refreshToken = "com.inyourface.refreshToken"
        case tokenExpiry = "com.inyourface.tokenExpiry"
        case userEmail = "com.inyourface.userEmail"
    }

    enum KeychainError: Error, LocalizedError {
        case saveFailed(status: OSStatus)
        case loadFailed(status: OSStatus)
        case deleteFailed(status: OSStatus)
        case dataConversionFailed

        var errorDescription: String? {
            switch self {
            case .saveFailed(let status):
                return "Failed to save to Keychain: \(status)"
            case .loadFailed(let status):
                return "Failed to load from Keychain: \(status)"
            case .deleteFailed(let status):
                return "Failed to delete from Keychain: \(status)"
            case .dataConversionFailed:
                return "Failed to convert data"
            }
        }
    }

    // MARK: - Public Methods

    /// Save token securely to Keychain
    func saveToken(_ token: String, for key: KeychainKey) throws {
        guard let data = token.data(using: .utf8) else {
            throw KeychainError.dataConversionFailed
        }

        // Delete existing item first
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        // Add new item
        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
            kSecAttrSynchronizable as String: false  // Don't sync to iCloud
        ]

        let status = SecItemAdd(addQuery as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw KeychainError.saveFailed(status: status)
        }
    }

    /// Load token from Keychain
    func loadToken(for key: KeychainKey) throws -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            throw KeychainError.loadFailed(status: status)
        }

        return token
    }

    /// Delete token from Keychain
    func deleteToken(for key: KeychainKey) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.deleteFailed(status: status)
        }
    }

    /// Clear all tokens (sign out)
    func clearAllTokens() throws {
        try deleteToken(for: .accessToken)
        try deleteToken(for: .refreshToken)
        try deleteToken(for: .tokenExpiry)
        try deleteToken(for: .userEmail)
    }

    /// Check if access token exists
    func hasAccessToken() -> Bool {
        do {
            _ = try loadToken(for: .accessToken)
            return true
        } catch {
            return false
        }
    }
}
