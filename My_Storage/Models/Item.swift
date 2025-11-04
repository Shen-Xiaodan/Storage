import Foundation
import SwiftUI

struct Item: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var quantity: Int
    var category: String
    var purchaseDate: Date
    var expiryDate: Date?
    var note: String
    
    init(name: String, quantity: Int = 1, category: String = "其他", purchaseDate: Date = Date(), expiryDate: Date? = nil, note: String = "") {
        self.name = name
        self.quantity = quantity
        self.category = category
        self.purchaseDate = purchaseDate
        self.expiryDate = expiryDate
        self.note = note
    }
    
    static func == (lhs: Item, rhs: Item) -> Bool {
        lhs.id == rhs.id
    }
}
