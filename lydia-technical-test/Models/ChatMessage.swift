//
//  ChatMessage.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 22/08/2025.
//

import Foundation

enum MessageType {
    case text
    case moneyRequest
    case moneySend
}

enum MessageDirection {
    case incoming
    case outgoing
}

struct ChatMessage {
    let id: UUID
    let text: String
    let type: MessageType
    let direction: MessageDirection
    let timestamp: Date
    let amount: Double?
    
    init(text: String, type: MessageType, direction: MessageDirection, amount: Double? = nil) {
        self.id = UUID()
        self.text = text
        self.type = type
        self.direction = direction
        self.timestamp = Date()
        self.amount = amount
    }
}