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
    var lastReadIndex: Int = 0 // 마지막으로 읽은 위치 저장!
    var lastReadDate: Date = Date.now // 가장 최근에 읽은 명언집 찾기용!
    
    @Relationship(deleteRule: .cascade, inverse: \Quote.book)
    var quotes: [Quote]
    
    // 항상 order 순서대로 정렬된 명언 배열 반환!
    var sortedQuotes: [Quote] {
        quotes.sorted { $0.order < $1.order }
    }
    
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
    var order: Int
    var book: QuoteBook?
    
    init(text: String, author: String, isLiked: Bool = false, order: Int = 0) {
        self.text = text
        self.author = author
        self.isLiked = isLiked
        self.order = order
    }
}
