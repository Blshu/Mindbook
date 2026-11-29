//
//  ReorderQuotesSheet.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI
import SwiftData

struct ReorderQuotesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var book: QuoteBook
    @State private var orderedQuotes: [Quote] = []
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(orderedQuotes) { quote in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("“\(quote.text)”")
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(2)
                        
                        Text("- \(quote.author)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .onMove(perform: moveQuote)
            }
            .environment(\.editMode, .constant(.active)) // 열자마자 바로 드래그 손잡이 표시!
            .navigationTitle("명언 순서 변경")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                orderedQuotes = book.sortedQuotes
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") {
                        saveOrder()
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
    
    private func moveQuote(from source: IndexSet, to destination: Int) {
        orderedQuotes.move(fromOffsets: source, toOffset: destination)
        saveOrder()
    }
    
    private func saveOrder() {
        for (index, quote) in orderedQuotes.enumerated() {
            quote.order = index
        }
    }
}