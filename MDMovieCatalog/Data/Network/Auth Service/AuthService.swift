//
//  AuthService.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 31.10.2026.
//

import Foundation

protocol AuthServiceProtocol: AnyObject {
    func login(credentials: LoginCredentials, completion: @escaping (Result<Void, NetworkServiceError>) -> Void)
    func register(data: UserRegisterModel, completion: @escaping (Result<Void, NetworkServiceError>) -> Void)
    func logout(completion: @escaping () -> Void)
    var isAuthenticated: Bool { get }
}

final class AuthService: TokenRefresher, AuthServiceProtocol {
    private let authService: AuthNetworkProtocol
    private let keychainService: KeyChainServiceProtocol
    
    private(set) var currentToken: String?
    
    private let refreshQueue = DispatchQueue(label: "AuthService.refreshQueue")
    private var isRefreshing = false
    private var pendingRefreshCompletions: [(Bool) -> Void] = []
    
    var isAuthenticated: Bool {
        return currentToken != nil
    }
    
    init(authService: AuthNetworkProtocol, keychainService: KeyChainServiceProtocol) {
        self.authService = authService
        self.keychainService = keychainService
        self.currentToken = keychainService.loadToken()
    }
    
    func login(credentials: LoginCredentials, completion: @escaping (Result<Void, NetworkServiceError>) -> Void) {
        authService.login(credentials: credentials) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.currentToken = response.token
                self.keychainService.saveToken(response.token)
                self.keychainService.saveCredentials(credentials)
                completion(.success(()))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func register(data: UserRegisterModel, completion: @escaping (Result<Void, NetworkServiceError>) -> Void) {
        authService.register(data: data) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.currentToken = response.token
                self.keychainService.saveToken(response.token)
                self.keychainService.saveCredentials(
                    LoginCredentials(username: data.userName, password: data.password)
                )
                completion(.success(()))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func logout(completion: @escaping () -> Void) {
        authService.logout { [weak self] _ in
            guard let self = self else { return }
            
            self.currentToken = nil
            self.keychainService.deleteAll()
            completion()
        }
    }
    
    func refreshToken(completion: @escaping (Bool) -> Void) {
        refreshQueue.async { [self] in
            pendingRefreshCompletions.append(completion)

            guard !isRefreshing else { return }
            isRefreshing = true

            guard let credentials = keychainService.loadCredentials() else {
                finishRefresh(success: false)
                return
            }

            authService.login(credentials: credentials) { [self] result in
                refreshQueue.async { [self] in
                    switch result {
                    case .success(let response):
                        currentToken = response.token
                        keychainService.saveToken(response.token)
                        finishRefresh(success: true)

                    case .failure(let error):
                        if isCredentialsRejected(error) {
                            currentToken = nil
                            keychainService.deleteAll()
                        }
                        finishRefresh(success: false)
                    }
                }
            }
        }
    }

    private func finishRefresh(success: Bool) {
        isRefreshing = false
        let completions = pendingRefreshCompletions
        pendingRefreshCompletions.removeAll()

        completions.forEach { $0(success) }
    }

    private func isCredentialsRejected(_ error: NetworkServiceError) -> Bool {
        switch error {
        case .unauthorized:
            return true
        case .requestFailed(let status, _):
            return status == .badRequest || status == .unauthorized || status == .forbidden
        default:
            return false
        }
    }
}
