//
//  UserDetailViewController.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 20/08/2025.
//

import UIKit
import Combine

class UserDetailViewController: UIViewController {
    
    // MARK: - Properties
    
    private let viewModel: UserDetailViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Views
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 50
        imageView.backgroundColor = .systemGray5
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var friendButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(friendButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var moneyButtonsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private lazy var sendMoneyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("💸 Envoyer", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(sendMoneyButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var askMoneyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("💰 Demander", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemOrange
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(askMoneyButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - Initialization
    
    init(user: User) {
        self.viewModel = UserDetailViewModel(user: user)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        configureWithUser()
        
        Task {
            await viewModel.loadData()
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        title = "Détails"
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(profileImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(friendButton)
        contentView.addSubview(moneyButtonsStackView)
        contentView.addSubview(mainStackView)
        contentView.addSubview(loadingIndicator)
        
        moneyButtonsStackView.addArrangedSubview(sendMoneyButton)
        moneyButtonsStackView.addArrangedSubview(askMoneyButton)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            profileImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            profileImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 100),
            profileImageView.heightAnchor.constraint(equalToConstant: 100),
            
            nameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            friendButton.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 16),
            friendButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            friendButton.widthAnchor.constraint(equalToConstant: 200),
            friendButton.heightAnchor.constraint(equalToConstant: 44),
            
            moneyButtonsStackView.topAnchor.constraint(equalTo: friendButton.bottomAnchor, constant: 16),
            moneyButtonsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            moneyButtonsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            moneyButtonsStackView.heightAnchor.constraint(equalToConstant: 44),
            
            mainStackView.topAnchor.constraint(equalTo: moneyButtonsStackView.bottomAnchor, constant: 20),
            mainStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            mainStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: friendButton.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: friendButton.centerYAnchor)
        ])
    }
    
    private func setupBindings() {
        viewModel.$isFriend
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateFriendButton()
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                    self?.friendButton.isHidden = true
                } else {
                    self?.loadingIndicator.stopAnimating()
                    self?.friendButton.isHidden = false
                }
            }
            .store(in: &cancellables)
        
        viewModel.$profileImage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.profileImageView.image = image ?? UIImage(systemName: "person.circle.fill")
            }
            .store(in: &cancellables)
        
        viewModel.$successMessage
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] message in
                self?.showSuccessAlert(message: message)
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] message in
                self?.showErrorAlert(message: message)
            }
            .store(in: &cancellables)
    }
    
    private func configureWithUser() {
        nameLabel.text = viewModel.user.fullName
        profileImageView.image = UIImage(systemName: "person.circle.fill")
        setupUserInfoSections()
    }
    
    private func setupUserInfoSections() {
        mainStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for section in viewModel.userSections {
            let sectionView = createSection(title: section.title, items: section.items.map { ($0.key, $0.value) })
            mainStackView.addArrangedSubview(sectionView)
        }
    }
    
    private func updateFriendButton() {
        friendButton.setTitle(viewModel.friendButtonTitle, for: .normal)
        friendButton.backgroundColor = viewModel.friendButtonBackgroundColor
        friendButton.setTitleColor(.white, for: .normal)
    }
    
    // MARK: - Actions
    
    @objc private func friendButtonTapped() {
        Task {
            await viewModel.toggleFriendStatus()
        }
    }
    
    @objc private func sendMoneyButtonTapped() {
        let chatViewController = ChatViewController(user: viewModel.user, action: .send)
        navigationController?.pushViewController(chatViewController, animated: true)
    }
    
    @objc private func askMoneyButtonTapped() {
        let chatViewController = ChatViewController(user: viewModel.user, action: .ask)
        navigationController?.pushViewController(chatViewController, animated: true)
    }
    
    // MARK: - UI Creation Methods
    
    private func createSection(title: String, items: [(String, String)]) -> UIView {
        let sectionView = UIView()
        sectionView.backgroundColor = .secondarySystemBackground
        sectionView.layer.cornerRadius = 12
        sectionView.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = .label
        stackView.addArrangedSubview(titleLabel)
        
        let separator = UIView()
        separator.backgroundColor = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.heightAnchor.constraint(equalToConstant: 1).isActive = true
        stackView.addArrangedSubview(separator)
        
        for (key, value) in items {
            let itemView = createInfoItem(key: key, value: value)
            stackView.addArrangedSubview(itemView)
        }
        
        sectionView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: sectionView.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: sectionView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: sectionView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: sectionView.bottomAnchor, constant: -16)
        ])
        
        return sectionView
    }
    
    private func createInfoItem(key: String, value: String) -> UIView {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let keyLabel = UILabel()
        keyLabel.text = key
        keyLabel.font = .systemFont(ofSize: 16, weight: .medium)
        keyLabel.textColor = .secondaryLabel
        keyLabel.numberOfLines = 0
        keyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 16)
        valueLabel.textColor = .label
        valueLabel.numberOfLines = 0
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(keyLabel)
        containerView.addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            keyLabel.topAnchor.constraint(greaterThanOrEqualTo: containerView.topAnchor, constant: 4),
            keyLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            keyLabel.widthAnchor.constraint(equalTo: containerView.widthAnchor, multiplier: 0.35),
            keyLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            keyLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -4),
            
            valueLabel.topAnchor.constraint(greaterThanOrEqualTo: containerView.topAnchor, constant: 4),
            valueLabel.leadingAnchor.constraint(equalTo: keyLabel.trailingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            valueLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            valueLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -4)
        ])
        
        return containerView
    }
    
    // MARK: - Alert Methods
    
    private func showSuccessAlert(message: String) {
        let alert = UIAlertController(title: "Succès", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.viewModel.clearMessages()
        })
        present(alert, animated: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Erreur", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.viewModel.clearMessages()
        })
        present(alert, animated: true)
    }
}
