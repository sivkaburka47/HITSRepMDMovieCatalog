//
//  KeyChainService.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 16.12.2026.
//

import Foundation
import Security

final class KeyChainService: KeyChainServiceProtocol {
    private let service = "MDMovieCatalog"

    private enum Key {
        static let token = "authToken"
        static let credentials = "credentials"
    }

    func saveToken(_ token: String) {
        save(Data(token.utf8), for: Key.token)
    }

    func loadToken() -> String? {
        guard let data = load(for: Key.token) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func saveCredentials(_ credentials: LoginCredentials) {
        guard let data = try? JSONEncoder().encode(credentials) else { return }
        save(data, for: Key.credentials)
    }

    func loadCredentials() -> LoginCredentials? {
        guard let data = load(for: Key.credentials) else { return nil }
        return try? JSONDecoder().decode(LoginCredentials.self, from: data)
    }

    func deleteAll() {
        delete(account: nil)
    }

    private func baseQuery(account: String?) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        if let account {
            query[kSecAttrAccount as String] = account
        }
        return query
    }

    private func save(_ data: Data, for account: String) {
        delete(account: account)

        var query = baseQuery(account: account)
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(query as CFDictionary, nil)
        if status != errSecSuccess {
            log("save", status)
        }
    }

    private func load(for account: String) -> Data? {
        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else {
            if status != errSecItemNotFound {
                log("load", status)
            }
            return nil
        }
        return result as? Data
    }

    private func delete(account: String?) {
        let status = SecItemDelete(baseQuery(account: account) as CFDictionary)
        if status != errSecSuccess && status != errSecItemNotFound {
            log("delete", status)
        }
    }

    private func log(_ operation: String, _ status: OSStatus) {
        let message = SecCopyErrorMessageString(status, nil) as String? ?? "\(status)"
        print("Keychain \(operation) error: \(message)")
    }
}
