//
//  SignUpViewModel.swift
//  MDMovieCatalog
//
//  Created by Станислав Дейнекин on 15.10.2024.
//

import Foundation

final class SignUpViewModel {
    typealias Dependencies = HasAuthService

    struct Form {
        var userName: String?
        var name: String?
        var password: String?
        var confirmPassword: String?
        var email: String?
        var birthDate: Date?
        var gender: Gender?
    }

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

    func register(form: Form) {
        guard !isLoading else { return }

        let model: UserRegisterModel
        switch makeRegisterModel(from: form) {
        case .success(let result):
            model = result
        case .failure(let error):
            onError?(error.message)
            return
        }

        isLoading = true

        dependencies.authService.register(data: model) { [weak self] result in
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

private extension SignUpViewModel {
    enum ValidationError: Error {
        case emptyUserName
        case emptyName
        case emptyPassword
        case emptyConfirmPassword
        case passwordsMismatch
        case emptyEmail
        case invalidEmail
        case emptyBirthDate
        case birthDateInFuture
        case emptyGender

        var message: String {
            switch self {
            case .emptyUserName:
                return "Логин не может быть пустым"
            case .emptyName:
                return "Имя не может быть пустым"
            case .emptyPassword:
                return "Пароль не может быть пустым"
            case .emptyConfirmPassword:
                return "Подтверждение пароля не может быть пустым"
            case .passwordsMismatch:
                return "Пароли не совпадают"
            case .emptyEmail:
                return "Email не может быть пустым"
            case .invalidEmail:
                return "Неверный формат email"
            case .emptyBirthDate:
                return "Дата рождения не может быть пустой"
            case .birthDateInFuture:
                return "Дата рождения не может быть в будущем"
            case .emptyGender:
                return "Выберите пол"
            }
        }
    }

    static let birthDateFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    func makeRegisterModel(from form: Form) -> Result<UserRegisterModel, ValidationError> {
        let userName = form.userName.trimmed
        let name = form.name.trimmed
        let email = form.email.trimmed
        let password = form.password ?? ""
        let confirmPassword = form.confirmPassword ?? ""

        guard !userName.isEmpty else { return .failure(.emptyUserName) }
        guard !name.isEmpty else { return .failure(.emptyName) }
        guard !password.isEmpty else { return .failure(.emptyPassword) }
        guard !confirmPassword.isEmpty else { return .failure(.emptyConfirmPassword) }
        guard password == confirmPassword else { return .failure(.passwordsMismatch) }
        guard !email.isEmpty else { return .failure(.emptyEmail) }
        guard isValidEmail(email) else { return .failure(.invalidEmail) }
        guard let birthDate = form.birthDate else { return .failure(.emptyBirthDate) }
        guard birthDate <= Date() else { return .failure(.birthDateInFuture) }
        guard let gender = form.gender else { return .failure(.emptyGender) }

        return .success(
            UserRegisterModel(
                userName: userName,
                name: name,
                password: password,
                email: email,
                birthDate: Self.birthDateFormatter.string(from: birthDate),
                gender: gender
            )
        )
    }

    func isValidEmail(_ email: String) -> Bool {
        let pattern = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return email.range(of: "^\(pattern)$", options: .regularExpression) != nil
    }

    static func message(for error: NetworkServiceError) -> String {
        switch error {
        case .noInternet:
            return "Нет подключения к интернету"
        case .requestFailed(let statusCode, _) where statusCode == .badRequest || statusCode == .conflict:
            return "Не удалось зарегистрироваться. Возможно, логин или email уже заняты"
        default:
            return "Не удалось зарегистрироваться. Попробуйте позже"
        }
    }
}

private extension Optional where Wrapped == String {
    var trimmed: String {
        (self ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
