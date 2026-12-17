//
//  SignInViewModel.swift
//  MDMovieCatalog
//
//  Created by Станислав Дейнекин on 15.10.2024.
//

import Foundation

final class SignInViewModel {
    typealias Dependencies = HasAuthService

    var onLoadingChange: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    private let dependencies: Dependencies
    private weak var appRouter: AppRouter?

    private var isLoading = false {
        didSet { onLoadingChange?(isLoading) }
    }

    init(dependencies: Dependencies, appRouter: AppRouter) {
        self.dependencies = dependencies
        self.appRouter = appRouter
    }

    func login(username: String?, password: String?) {
        guard !isLoading else { return }

        let username = username?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = password ?? ""

        if let error = validate(username: username, password: password) {
            onError?(error.message)
            return
        }

        isLoading = true
        let credentials = LoginCredentials(username: username, password: password)

        dependencies.authService.login(credentials: credentials) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoading = false

                switch result {
                case .success:
                    self.appRouter?.navigateToMain()
                case .failure(let error):
                    self.onError?(Self.message(for: error))
                }
            }
        }
    }
}

private extension SignInViewModel {
    enum ValidationError {
        case emptyUsername
        case emptyPassword

        var message: String {
            switch self {
            case .emptyUsername:
                return "Логин не может быть пустым"
            case .emptyPassword:
                return "Пароль не может быть пустым"
            }
        }
    }

    func validate(username: String, password: String) -> ValidationError? {
        if username.isEmpty {
            return .emptyUsername
        }
        if password.isEmpty {
            return .emptyPassword
        }
        return nil
    }

    static func message(for error: NetworkServiceError) -> String {
        switch error {
        case .noInternet:
            return "Нет подключения к интернету"
        case .unauthorized:
            return "Неверный логин или пароль"
        case .requestFailed(let statusCode, _) where statusCode == .badRequest || statusCode == .unauthorized:
            return "Неверный логин или пароль"
        default:
            return "Не удалось войти. Попробуйте позже"
        }
    }
}
