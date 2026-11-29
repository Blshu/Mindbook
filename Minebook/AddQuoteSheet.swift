//
//  AddQuoteSheet.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI
import SwiftData

struct AddQuoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    let book: QuoteBook
    
    @State private var text = ""
    @State private var author = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("명언 문장") {
                    TextField("문장을 입력하세요", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("출처 / 말한 사람") {
                    TextField("이름 (비워두면 '작자 미상')", text: $author)
                }
            }
            .navigationTitle("새 명언 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        saveQuote()
                    }
                    .bold()
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveQuote() {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAuthor = author.trimmingCharacters(in: .whitespaces)
        
        let newQuote = Quote(
            text: trimmedText,
            author: trimmedAuthor.isEmpty ? "작자 미상" : trimmedAuthor
        )
        book.quotes.append(newQuote)
        dismiss()
    }
}