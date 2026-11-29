//
//  AddQuoteBookSheet.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI
import SwiftData

struct AddQuoteBookSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var subtitle = ""
    @State private var selectedColor = "indigo"
    
    private let colorOptions: [(name: String, color: Color)] = [
        ("indigo", .indigo),
        ("teal", .teal),
        ("pink", .pink),
        ("orange", .orange),
        ("blue", .blue)
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("명언집 정보") {
                    TextField("제목 (예: 인생 좌우명)", text: $title)
                    TextField("짧은 설명 (예: 지칠 때마다 꺼내보는 한 줄)", text: $subtitle)
                }
                
                Section("카드 테마 컬러") {
                    HStack(spacing: 16) {
                        ForEach(colorOptions, id: \.name) { item in
                            Circle()
                                .fill(item.color.gradient)
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Circle()
                                        .strokeBorder(.white, lineWidth: selectedColor == item.name ? 3 : 0)
                                )
                                .scaleEffect(selectedColor == item.name ? 1.1 : 1.0)
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.25)) {
                                        selectedColor = item.name
                                    }
                                }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("새 명언집")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("만들기") {
                        saveBook()
                    }
                    .bold()
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func saveBook() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        let trimmedSubtitle = subtitle.trimmingCharacters(in: .whitespaces)
        
        let newBook = QuoteBook(
            title: trimmedTitle,
            subtitle: trimmedSubtitle.isEmpty ? "나만의 기록" : trimmedSubtitle,
            colorName: selectedColor
        )
        modelContext.insert(newBook)
        dismiss()
    }
}