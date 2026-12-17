//
//  SignUpViewController.swift
//  MDMovieCatalog
//
//  Created by Станислав Дейнекин on 10.10.2024.
//

import UIKit

class SignUpViewController: UIViewController, InputFieldViewDelegate {
    private let viewModel: SignUpViewModel
    
    private var containerView: UIView!
    private var topGradientView: UIView!
    private var bottomGradientView: UIView!
    private var containerMenuView: UIView!
    private var signUpButton: ButtonView!
    private var loginInputField: InputFieldView!
    private var mailInputField: InputFieldView!
    private var nameInputField: InputFieldView!
    private var passwordInputField: InputFieldView!
    private var confirmPasswordInputField: InputFieldView!
    private var birthDateInputField: InputFieldView!
    private var genderSwitchView: GenderSwitchView!
    
    init(viewModel: SignUpViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.dark
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
        
        configureSignUpButton()
        configureContainerMenuView()
        configureImageViews()
        configureGradientViews()
        configureHeader()
        bindViewModel()
    }
    
    private func bindViewModel() {
        viewModel.onError = { [weak self] message in
            self?.showAlert(title: "Ошибка", message: message)
        }
        
        viewModel.onLoadingChange = { [weak self] isLoading in
            self?.setLoading(isLoading)
        }
    }
    
    private func setLoading(_ isLoading: Bool) {
        view.isUserInteractionEnabled = !isLoading
        if isLoading {
            view.endEditing(true)
            signUpButton.changeButtonType(to: .gray)
        } else {
            updateSignUpButtonState()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationItem.hidesBackButton = true
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if let topGradientLayer = topGradientView.layer.sublayers?.first as? CAGradientLayer {
            topGradientLayer.frame = topGradientView.bounds
        }
        
        if let bottomGradientLayer = bottomGradientView.layer.sublayers?.first as? CAGradientLayer {
            bottomGradientLayer.frame = bottomGradientView.bounds
        }
    }
    
    private func configureHeader() {
        let backButton = BackButtonView()
        view.addSubview(backButton)
        NSLayoutConstraint.activate([
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            backButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 76)
        ])
        
        let titleLabel = UILabel()
        titleLabel.text = "Регистрация"
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont(name: "Manrope-Bold", size: 24)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .left
        titleLabel.numberOfLines = 0

        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.heightAnchor.constraint(equalToConstant: 40),
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 76),
            titleLabel.leadingAnchor.constraint(equalTo: backButton.leadingAnchor, constant: 48)
        ])
    }
    
    private func configureContainerMenuView() {
        containerMenuView = UIView()
        containerMenuView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(containerMenuView)
        NSLayoutConstraint.activate([
            containerMenuView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerMenuView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            containerMenuView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            containerMenuView.bottomAnchor.constraint(equalTo: signUpButton.topAnchor, constant: -32),
            containerMenuView.heightAnchor.constraint(equalToConstant: 384)
        ])
        
        genderSwitchView = GenderSwitchView()
        genderSwitchView.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(genderSwitchView)
        NSLayoutConstraint.activate([
            genderSwitchView.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            genderSwitchView.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            genderSwitchView.bottomAnchor.constraint(equalTo: containerMenuView.bottomAnchor),
            genderSwitchView.heightAnchor.constraint(equalToConstant: 48)
        ])
        
        birthDateInputField = InputFieldView(placeholder: "Дата рождения", type: .date)
        birthDateInputField.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(birthDateInputField)
        NSLayoutConstraint.activate([
            birthDateInputField.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            birthDateInputField.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            birthDateInputField.bottomAnchor.constraint(equalTo: genderSwitchView.topAnchor, constant: -8),
            birthDateInputField.heightAnchor.constraint(equalToConstant: 48)
        ])
        birthDateInputField.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingDidEnd)
        
        confirmPasswordInputField = InputFieldView(placeholder: "Подтвердите пароль", type: .password)
        confirmPasswordInputField.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(confirmPasswordInputField)
        NSLayoutConstraint.activate([
            confirmPasswordInputField.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            confirmPasswordInputField.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            confirmPasswordInputField.bottomAnchor.constraint(equalTo: birthDateInputField.topAnchor, constant: -8),
            confirmPasswordInputField.heightAnchor.constraint(equalToConstant: 48)
        ])
        confirmPasswordInputField.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingDidEnd)
        
        passwordInputField = InputFieldView(placeholder: "Пароль", type: .password)
        passwordInputField.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(passwordInputField)
        NSLayoutConstraint.activate([
            passwordInputField.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            passwordInputField.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            passwordInputField.bottomAnchor.constraint(equalTo: confirmPasswordInputField.topAnchor, constant: -8),
            passwordInputField.heightAnchor.constraint(equalToConstant: 48)
        ])
        passwordInputField.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingDidEnd)
        
        nameInputField = InputFieldView(placeholder: "Имя", type: .text)
        nameInputField.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(nameInputField)
        NSLayoutConstraint.activate([
            nameInputField.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            nameInputField.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            nameInputField.bottomAnchor.constraint(equalTo: passwordInputField.topAnchor, constant: -8),
            nameInputField.heightAnchor.constraint(equalToConstant: 48)
        ])
        nameInputField.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingDidEnd)
        
        mailInputField = InputFieldView(placeholder: "Электронная почта", type: .text)
        mailInputField.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(mailInputField)
        NSLayoutConstraint.activate([
            mailInputField.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            mailInputField.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            mailInputField.bottomAnchor.constraint(equalTo: nameInputField.topAnchor, constant: -8),
            mailInputField.heightAnchor.constraint(equalToConstant: 48)
        ])
        mailInputField.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingDidEnd)
        
        loginInputField = InputFieldView(placeholder: "Логин", type: .text)
        loginInputField.translatesAutoresizingMaskIntoConstraints = false
        containerMenuView.addSubview(loginInputField)
        NSLayoutConstraint.activate([
            loginInputField.leadingAnchor.constraint(equalTo: containerMenuView.leadingAnchor),
            loginInputField.trailingAnchor.constraint(equalTo: containerMenuView.trailingAnchor),
            loginInputField.bottomAnchor.constraint(equalTo: mailInputField.topAnchor, constant: -8),
            loginInputField.heightAnchor.constraint(equalToConstant: 48)
        ])
        loginInputField.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingDidEnd)
    }
    
    private func configureSignUpButton() {
        signUpButton = ButtonView(title: "Зарегистрироваться", color: .hint)
        signUpButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(signUpButton)
        NSLayoutConstraint.activate([
            signUpButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            signUpButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            signUpButton.heightAnchor.constraint(equalToConstant: 48),
            signUpButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            signUpButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
        signUpButton.addTarget(self, action: #selector(signUpButtonTapped), for: .touchUpInside)
    }

    private func configureGradientViews() {
        topGradientView = UIView()
        topGradientView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(topGradientView)

        let topGradientLayer = CAGradientLayer()
        topGradientLayer.colors = [
            UIColor(red: 30/255, green: 30/255, blue: 30/255, alpha: 1.0).cgColor,
            UIColor(red: 30/255, green: 30/255, blue: 30/255, alpha: 0.0).cgColor
        ]
        topGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        topGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        topGradientLayer.frame = topGradientView.bounds
        topGradientView.layer.addSublayer(topGradientLayer)

        NSLayoutConstraint.activate([
            topGradientView.topAnchor.constraint(equalTo: containerView.topAnchor),
            topGradientView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            topGradientView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            topGradientView.heightAnchor.constraint(equalToConstant: 314)
        ])

        bottomGradientView = UIView()
        bottomGradientView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(bottomGradientView)

        let bottomGradientLayer = CAGradientLayer()
        bottomGradientLayer.colors = [
            UIColor(red: 26/255, green: 26/255, blue: 26/255, alpha: 0.0).cgColor,
            UIColor(red: 26/255, green: 26/255, blue: 26/255, alpha: 1.0).cgColor
        ]
        bottomGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        bottomGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        bottomGradientLayer.frame = bottomGradientView.bounds
        bottomGradientView.layer.addSublayer(bottomGradientLayer)

        NSLayoutConstraint.activate([
            bottomGradientView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            bottomGradientView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            bottomGradientView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            bottomGradientView.heightAnchor.constraint(equalToConstant: 314)
        ])
    }

    private func configureImageViews() {
        containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = 24
        containerView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        view.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: containerMenuView.topAnchor, constant: -32)
        ])

        var imageViews: [UIImageView] = []

        for i in 0..<6 {
            let imageView = UIImageView()
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.image = UIImage(named: "imgContainer_\(i + 1)")
            imageViews.append(imageView)
            containerView.addSubview(imageView)
        }

        for (index, imageView) in imageViews.enumerated() {
            NSLayoutConstraint.activate([
                imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            ])

            if index == 0 {
                imageView.topAnchor.constraint(equalTo: containerView.topAnchor).isActive = true
            } else {
                imageView.topAnchor.constraint(equalTo: imageViews[index - 1].bottomAnchor, constant: 10).isActive = true
            }
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func signUpButtonTapped() {
        let isBirthDateSelected = !(birthDateInputField.textField.text ?? "").isEmpty
        
        let form = SignUpViewModel.Form(
            userName: loginInputField.textField.text,
            name: nameInputField.textField.text,
            password: passwordInputField.textField.text,
            confirmPassword: confirmPasswordInputField.textField.text,
            email: mailInputField.textField.text,
            birthDate: isBirthDateSelected ? birthDateInputField.datePicker.date : nil,
            gender: genderSwitchView.selectedGender.flatMap(Gender.init(rawValue:))
        )
        
        viewModel.register(form: form)
    }
    
    private func updateSignUpButtonState() {
        let login = loginInputField.textField.text ?? ""
        let mail = mailInputField.textField.text ?? ""
        let name = nameInputField.textField.text ?? ""
        let password = passwordInputField.textField.text ?? ""
        let confirmPassword = confirmPasswordInputField.textField.text ?? ""
        let birthDate = birthDateInputField.textField.text ?? ""

        let allFieldsFilled = !login.isEmpty && !mail.isEmpty && !name.isEmpty && !password.isEmpty && !confirmPassword.isEmpty && !birthDate.isEmpty

        if allFieldsFilled {
            signUpButton.changeButtonType(to: .orange)
        } else {
            signUpButton.changeButtonType(to: .hint)
        }
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        updateSignUpButtonState()
    }
    
    func inputFieldDidClearText(_ inputField: InputFieldView) {
        updateSignUpButtonState()
    }
        
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

}
