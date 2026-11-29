//
//  Models.swift
//  Minebook
//
//  Created by 블슈 on 11/29/26.
//

import SwiftUI
import SwiftData

@Model
final class QuoteBook {
    var title: String
    var subtitle: String
    var colorName: String
    var isFavorite: Bool
    
    @Relationship(deleteRule: .cascade)
    var quotes: [Quote]
    
    var accentColor: Color {
        switch colorName {
        case "indigo": return .indigo
        case "teal": return .teal
        case "pink": return .pink
        case "orange": return .orange
        default: return .blue
        }
    }
    
    init(title: String, subtitle: String, colorName: String = "indigo", isFavorite: Bool = false, quotes: [Quote] = []) {
        self.title = title
        self.subtitle = subtitle
        self.colorName = colorName
        self.isFavorite = isFavorite
        self.quotes = quotes
    }
}

@Model
final class Quote {
    var text: String
    var author: String
    var isLiked: Bool
    
    init(text: String, author: String, isLiked: Bool = false) {
        self.text = text
        self.author = author
        self.isLiked = isLiked
    }
}
