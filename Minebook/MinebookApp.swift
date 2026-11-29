//
//  MinebookApp.swift
//  Minebook
//
//  Created by 블슈 on 11/29/26.
//

import SwiftUI
import SwiftData

@main
struct MinebookApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [QuoteBook.self, Quote.self]) // 이 줄 추가!
    }
}
