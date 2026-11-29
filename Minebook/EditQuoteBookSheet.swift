//
//  EditQuoteBookSheet.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI
import SwiftData

struct EditQuoteBookSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var book: QuoteBook
    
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
                    TextField("제목", text: $title)
                    TextField("짧은 설명", text: $subtitle)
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
            .navigationTitle("명언집 수정")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                // 기존 값 불러오기
                title = book.title
                subtitle = book.subtitle
                selectedColor = book.colorName
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") {
                        saveChanges()
                    }
                    .bold()
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func saveChanges() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        let trimmedSubtitle = subtitle.trimmingCharacters(in: .whitespaces)
        
        book.title = trimmedTitle
        book.subtitle = trimmedSubtitle.isEmpty ? "나만의 기록" : trimmedSubtitle
        book.colorName = selectedColor
        dismiss()
    }
}