//
//  FriendsViewController.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 22/08/2025.
//

import UIKit
import CoreData

class FriendsViewController: UIViewController {
    
    // MARK: - Properties
    
    private let friendService: FriendServiceProtocol = FriendService()
    private var friends: [User] = []
    
    // MARK: - Views
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .systemBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        return tableView
    }()
    
    private lazy var emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private lazy var emptyImageView: UIImageView = {
        let imageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 60, weight: .thin)
        imageView.image = UIImage(systemName: "person.2.slash", withConfiguration: config)
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var emptyTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Aucun ami ajouté"
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var emptySubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Ajoutez des amis depuis la liste des utilisateurs pour les voir apparaître ici"
        label.font = .systemFont(ofSize: 16)
        label.textColor = .tertiaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var refreshControl: UIRefreshControl = {
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refreshFriends), for: .valueChanged)
        return refreshControl
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        registerCells()
        loadFriends()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadFriends()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        title = "Mes Amis"
        view.backgroundColor = .systemBackground
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(tableView)
        view.addSubview(emptyStateView)
        
        emptyStateView.addSubview(emptyImageView)
        emptyStateView.addSubview(emptyTitleLabel)
        emptyStateView.addSubview(emptySubtitleLabel)
        
        tableView.refreshControl = refreshControl
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            emptyStateView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            
            emptyImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),
            
            emptyTitleLabel.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 16),
            emptyTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            emptySubtitleLabel.topAnchor.constraint(equalTo: emptyTitleLabel.bottomAnchor, constant: 8),
            emptySubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptySubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptySubtitleLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor)
        ])
    }
    
    private func registerCells() {
        tableView.register(UserTableViewCell.self, forCellReuseIdentifier: UserTableViewCell.identifier)
    }
    
    // MARK: - Data Loading
    
    private func loadFriends() {
        Task {
            do {
                let users = try await friendService.getFriends()
                await MainActor.run {
                    self.friends = users
                    self.tableView.reloadData()
                    self.updateEmptyState()
                    self.refreshControl.endRefreshing()
                }
            } catch {
                await MainActor.run {
                    print("Erreur lors du chargement des amis: \(error)")
                    self.showErrorAlert()
                    self.refreshControl.endRefreshing()
                }
            }
        }
    }
    
    private func updateEmptyState() {
        let isEmpty = friends.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
    
    @objc private func refreshFriends() {
        loadFriends()
    }
    
    // MARK: - Error Handling
    
    private func showErrorAlert() {
        let alert = UIAlertController(
            title: "Erreur",
            message: "Impossible de charger la liste des amis",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showRemoveFriendAlert(for user: User, at indexPath: IndexPath) {
        let alert = UIAlertController(
            title: "Retirer cet ami",
            message: "Êtes-vous sûr de vouloir retirer \(user.fullName) de vos amis ?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Annuler", style: .cancel))
        alert.addAction(UIAlertAction(title: "Retirer", style: .destructive) { _ in
            self.removeFriend(user, at: indexPath)
        })
        
        present(alert, animated: true)
    }
    
    private func removeFriend(_ user: User, at indexPath: IndexPath) {
        Task {
            do {
                try await friendService.removeFriend(uuid: user.login.uuid)
                await MainActor.run {
                    self.friends.remove(at: indexPath.row)
                    self.tableView.deleteRows(at: [indexPath], with: .fade)
                    self.updateEmptyState()
                    
                    let alert = UIAlertController(title: "Succès", message: "Ami retiré avec succès", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            } catch {
                await MainActor.run {
                    let alert = UIAlertController(title: "Erreur", message: "Impossible de retirer cet ami", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            }
        }
    }
}

// MARK: - UITableView DataSource & Delegate

extension FriendsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return friends.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: UserTableViewCell.identifier, for: indexPath) as! UserTableViewCell
        let user = friends[indexPath.row]
        cell.configure(with: UserDisplayModel(from: user))
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let user = friends[indexPath.row]
        let detailViewController = UserDetailViewController(user: user)
        navigationController?.pushViewController(detailViewController, animated: true)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let user = friends[indexPath.row]
        
        let removeAction = UIContextualAction(style: .destructive, title: "Retirer") { _, _, completion in
            self.showRemoveFriendAlert(for: user, at: indexPath)
            completion(true)
        }
        removeAction.image = UIImage(systemName: "person.fill.xmark")
        
        let sendMoneyAction = UIContextualAction(style: .normal, title: "Envoyer") { _, _, completion in
            let chatViewController = ChatViewController(user: user, action: .send)
            self.navigationController?.pushViewController(chatViewController, animated: true)
            completion(true)
        }
        sendMoneyAction.backgroundColor = .systemGreen
        sendMoneyAction.image = UIImage(systemName: "dollarsign.arrow.circlepath")
        
        let askMoneyAction = UIContextualAction(style: .normal, title: "Demander") { _, _, completion in
            let chatViewController = ChatViewController(user: user, action: .ask)
            self.navigationController?.pushViewController(chatViewController, animated: true)
            completion(true)
        }
        askMoneyAction.backgroundColor = .systemOrange
        askMoneyAction.image = UIImage(systemName: "hand.raised.fill")
        
        return UISwipeActionsConfiguration(actions: [removeAction, sendMoneyAction, askMoneyAction])
    }
}
