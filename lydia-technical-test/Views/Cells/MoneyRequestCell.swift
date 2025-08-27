//
//  MoneyRequestCell.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 22/08/2025.
//

import UIKit

class MoneyRequestCell: UITableViewCell {
    
    static let identifier = "MoneyRequestCell"
    
    // MARK: - Views
    
    private lazy var bubbleView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 2
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var iconLabel: UILabel = {
        let label = UILabel()
        label.text = "💰"
        label.font = .systemFont(ofSize: 24)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Demande d'argent"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var amountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var timestampLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // MARK: - Constraints
    
    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!
    private var timestampLeadingConstraint: NSLayoutConstraint?
    private var timestampTrailingConstraint: NSLayoutConstraint?
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        timestampLeadingConstraint?.isActive = false
        timestampTrailingConstraint?.isActive = false
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(bubbleView)
        contentView.addSubview(timestampLabel)
        bubbleView.addSubview(stackView)
        
        stackView.addArrangedSubview(iconLabel)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(amountLabel)
        stackView.addArrangedSubview(messageLabel)
        
        leadingConstraint = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16)
        trailingConstraint = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        
        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.8),
            
            stackView.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -16),
            
            timestampLabel.topAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: 4),
            timestampLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    
    // MARK: - Configuration
    
    func configure(with message: ChatMessage) {
        if let amount = message.amount {
            amountLabel.text = String(format: "%.2f €", amount)
        }
        
        if !message.text.isEmpty {
            messageLabel.text = message.text
            messageLabel.isHidden = false
        } else {
            messageLabel.isHidden = true
        }
        
        timestampLabel.text = formatTimestamp(message.timestamp)
        
        updateBubbleStyle(for: message.direction)
        updateTimestampAlignment(for: message.direction)
    }
    
    private func updateBubbleStyle(for direction: MessageDirection) {
        switch direction {
        case .outgoing:
            bubbleView.backgroundColor = .systemOrange.withAlphaComponent(0.1)
            bubbleView.layer.borderColor = UIColor.systemOrange.cgColor
            titleLabel.textColor = .systemOrange
            amountLabel.textColor = .systemOrange
            messageLabel.textColor = .label
            leadingConstraint.isActive = false
            trailingConstraint.isActive = true
        case .incoming:
            bubbleView.backgroundColor = .systemOrange.withAlphaComponent(0.1)
            bubbleView.layer.borderColor = UIColor.systemOrange.cgColor
            titleLabel.textColor = .systemOrange
            amountLabel.textColor = .systemOrange
            messageLabel.textColor = .label
            trailingConstraint.isActive = false
            leadingConstraint.isActive = true
        }
    }
    
    private func updateTimestampAlignment(for direction: MessageDirection) {
        timestampLeadingConstraint?.isActive = false
        timestampTrailingConstraint?.isActive = false
        
        switch direction {
        case .outgoing:
            timestampLabel.textAlignment = .right
            timestampTrailingConstraint = timestampLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor)
            timestampTrailingConstraint?.isActive = true
        case .incoming:
            timestampLabel.textAlignment = .left
            timestampLeadingConstraint = timestampLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor)
            timestampLeadingConstraint?.isActive = true
        }
    }
    
    private func formatTimestamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
