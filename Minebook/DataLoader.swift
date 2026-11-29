//
//  DataLoader.swift
//  Minebook
//
//  Created by 블슈 on 11/29/26.
//

import Foundation
import SwiftData

// JSON 파싱 전용 임시 구조체 (Codable)
private struct QuoteBookDTO: Codable {
    let title: String
    let subtitle: String
    let colorName: String
    let isFavorite: Bool?
    let quotes: [QuoteDTO]
}

private struct QuoteDTO: Codable {
    let text: String
    let author: String
}

enum SampleDataLoader {
    static func seedIfNeeded(modelContext: ModelContext, isBooksEmpty: Bool) {
        // 이미 DB에 데이터가 있으면 중복 삽입 방지
        guard isBooksEmpty else { return }
        
        guard let url = Bundle.main.url(forResource: "quotes", withExtension: "json") else {
            print("⚠️ quotes.json 파일을 번들에서 찾을 수 없어!")
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decodedBooks = try JSONDecoder().decode([QuoteBookDTO].self, from: data)
            
            for item in decodedBooks {
                let quoteModels = item.quotes.map {
                    Quote(text: $0.text, author: $0.author)
                }
                let bookModel = QuoteBook(
                    title: item.title,
                    subtitle: item.subtitle,
                    colorName: item.colorName,
                    isFavorite: item.isFavorite ?? false,
                    quotes: quoteModels
                )
                modelContext.insert(bookModel)
            }
        } catch {
            print("⚠️ JSON 디코딩 실패: \(error)")
        }
    }
}
