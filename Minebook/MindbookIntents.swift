//
//  GetRandomQuoteIntent.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import AppIntents
import SwiftData
import Foundation

// 1️⃣ "랜덤 명언 알려줘" 인텐트
struct GetRandomQuoteIntent: AppIntent {
    static var title: LocalizedStringResource = "랜덤 명언 알려주기"
    static var description = IntentDescription("Mindbook에 저장된 명언 중 하나를 무작위로 읽어줍니다.")
    static var openAppWhenRun: Bool = false // 앱 안 열고 Siri가 바로 대답!

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = ModelContext(SharedContainer.container)
        let books = (try? context.fetch(FetchDescriptor<QuoteBook>())) ?? []
        let allQuotes = books.flatMap { $0.quotes }

        guard let randomQuote = allQuotes.randomElement() else {
            return .result(dialog: "아직 Mindbook에 등록된 명언이 없어요.")
        }

        let response = "“\(randomQuote.text)” — \(randomQuote.author)의 말입니다."
        return .result(dialog: IntentDialog(stringLiteral: response))
    }
}

// 2️⃣ "명언집 어디까지 읽었어?" 인텐트
struct GetReadingProgressIntent: AppIntent {
    static var title: LocalizedStringResource = "읽기 진행률 확인하기"
    static var description = IntentDescription("가장 최근에 읽던 명언집의 진행 상황을 알려줍니다.")
    static var openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = ModelContext(SharedContainer.container)
        var descriptor = FetchDescriptor<QuoteBook>(
            sortBy: [SortDescriptor(\QuoteBook.lastReadDate, order: .reverse)]
        )
        descriptor.fetchLimit = 1

        guard let latestBook = try? context.fetch(descriptor).first,
              !latestBook.sortedQuotes.isEmpty else {
            return .result(dialog: "최근에 읽은 명언집 기록이 아직 없어요.")
        }

        let total = latestBook.sortedQuotes.count
        let current = max(1, min(latestBook.lastReadIndex, total))
        let percent = Int((Double(current) / Double(total)) * 100)

        let response = "최근에 ‘\(latestBook.title)’ 명언집을 전체 \(total)문장 중 \(current)번째까지 읽으셨어요. 진행률은 \(percent)%입니다."
        return .result(dialog: IntentDialog(stringLiteral: response))
    }
}

// 3️⃣ Siri 및 Apple Intelligence 자동 단축어 등록
struct MindbookShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GetRandomQuoteIntent(),
            phrases: [
                "\(.applicationName)에서 랜덤 명언 알려줘",
                "\(.applicationName) 명언 하나 읽어줘",
                "오늘의 명언 \(.applicationName)에서 들려줘"
            ],
            shortTitle: "랜덤 명언 듣기",
            systemImageName: "quote.bubble.fill"
        )
        
        AppShortcut(
            intent: GetReadingProgressIntent(),
            phrases: [
                "\(.applicationName) 어디까지 읽었어",
                "\(.applicationName) 명언집 어디까지 읽었어",
                "\(.applicationName) 읽기 진행률 알려줘"
            ],
            shortTitle: "읽기 진행률 확인",
            systemImageName: "book.pages.fill"
        )
    }
}