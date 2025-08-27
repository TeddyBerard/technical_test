//
//  ChatViewController.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 22/08/2025.
//

import UIKit

enum MoneyAction {
    case ask
    case send
    
    var displayText: String {
        switch self {
        case .ask:
            return "Demander de l'argent"
        case .send:
            return "Envoyer de l'argent"
        }
    }
    
    var emoji: String {
        switch self {
        case .ask:
            return "💰"
        case .send:
            return "💸"
        }
    }
}

class ChatViewController: UIViewController {
    
    // MARK: - Properties
    
    private let user: User
    private let action: MoneyAction?
    private var messages: [ChatMessage] = []
    
    // MARK: - Views
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()
    
    // MARK: - Initialization
    
    init(user: User, action: MoneyAction?) {
        self.user = user
        self.action = action
        super.init(nibName: nil, bundle: nil)
        
        setupMockData()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        registerCells()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        title = "\(user.name.first) \(user.name.last)"
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func registerCells() {
        tableView.register(ChatMessageCell.self, forCellReuseIdentifier: ChatMessageCell.identifier)
        tableView.register(MoneyRequestCell.self, forCellReuseIdentifier: MoneyRequestCell.identifier)
        tableView.register(MoneySendCell.self, forCellReuseIdentifier: MoneySendCell.identifier)
    }
    
    private func setupMockData() {
        switch action {
        case .send:
            messages = [
                ChatMessage(text: "Salut ! Tu peux me rembourser pour le restaurant d'hier ?", type: .text, direction: .incoming),
                ChatMessage(text: "Bien sûr ! C'était combien déjà ?", type: .text, direction: .outgoing),
                ChatMessage(text: "Pour le restaurant italien", type: .moneyRequest, direction: .incoming, amount: 47.80),
                ChatMessage(text: "Parfait, je te rembourse maintenant", type: .text, direction: .outgoing),
                ChatMessage(text: "Merci pour hier soir !", type: .moneySend, direction: .outgoing, amount: 47.80),
                ChatMessage(text: "Reçu ! Merci beaucoup 😊", type: .text, direction: .incoming),
                ChatMessage(text: "De rien ! On se refait ça bientôt ?", type: .text, direction: .outgoing)
            ]
            
        case .ask:
            messages = [
                ChatMessage(text: "Hey ! Comment s'est passé le ciné hier ?", type: .text, direction: .incoming),
                ChatMessage(text: "Super ! Merci encore de m'avoir invité", type: .text, direction: .outgoing),
                ChatMessage(text: "Au fait, pour les tickets et les popcorns", type: .moneyRequest, direction: .outgoing, amount: 23.50),
                ChatMessage(text: "Ah oui c'est vrai ! Je t'envoie ça", type: .text, direction: .incoming),
                ChatMessage(text: "Voilà pour hier 🍿", type: .moneySend, direction: .incoming, amount: 23.50),
                ChatMessage(text: "Parfait merci ! 🎬", type: .text, direction: .outgoing),
                ChatMessage(text: "On remet ça la semaine prochaine ?", type: .text, direction: .incoming),
                ChatMessage(text: "Avec plaisir ! 😄", type: .text, direction: .outgoing)
            ]
            
        case .none:
            messages = [
                ChatMessage(text: "Salut ! Comment ça va ?", type: .text, direction: .incoming),
                ChatMessage(text: "Ça va bien, merci ! Et toi ?", type: .text, direction: .outgoing),
                ChatMessage(text: "Super ! Tu fais quoi ce weekend ?", type: .text, direction: .incoming),
                ChatMessage(text: "Pas grand chose, toi ?", type: .text, direction: .outgoing),
                ChatMessage(text: "On pourrait aller au restaurant si tu veux", type: .text, direction: .incoming),
                ChatMessage(text: "Bonne idée ! Tu as un endroit en tête ?", type: .text, direction: .outgoing),
                ChatMessage(text: "Il y a ce nouveau japonais en ville", type: .text, direction: .incoming),
                ChatMessage(text: "Parfait ! On dit samedi soir ?", type: .text, direction: .outgoing),
                ChatMessage(text: "Go ! Je réserve 👍", type: .text, direction: .incoming)
            ]
        }
    }
}

// MARK: - UITableView DataSource & Delegate

extension ChatViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = messages[indexPath.row]
        
        switch message.type {
        case .text:
            let cell = tableView.dequeueReusableCell(withIdentifier: ChatMessageCell.identifier, for: indexPath) as! ChatMessageCell
            cell.configure(with: message)
            return cell
            

        case .moneyRequest:
            let cell = tableView.dequeueReusableCell(withIdentifier: MoneyRequestCell.identifier, for: indexPath) as! MoneyRequestCell
            cell.configure(with: message)
            return cell
            
        case .moneySend:
            let cell = tableView.dequeueReusableCell(withIdentifier: MoneySendCell.identifier, for: indexPath) as! MoneySendCell
            cell.configure(with: message)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
