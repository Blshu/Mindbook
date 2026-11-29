//
//  QuoteDetailListView.swift
//  Minebook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI
import SwiftData

struct QuoteDetailListView: View {
    let book: QuoteBook
    @State private var currentIndex = 0
    
    var body: some View {
        ZStack {
            book.accentColor.opacity(0.18)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                if !book.quotes.isEmpty {
                    Text("\(currentIndex + 1) / \(book.quotes.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(.ultraThinMaterial))
                }
                
                TabView(selection: $currentIndex) {
                    ForEach(Array(book.quotes.enumerated()), id: \.element.id) { index, quote in
                        DetailQuoteCard(quote: quote, accentColor: book.accentColor)
                            .padding(.horizontal, 24)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .padding(.vertical, 16)
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailQuoteCard: View {
    @Bindable var quote: Quote
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("“\(quote.text)”")
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .foregroundStyle(.white)
            
            Text("- \(quote.author) -")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
            
            Spacer()
            
            HStack(spacing: 28) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        quote.isLiked.toggle()
                    }
                } label: {
                    Image(systemName: quote.isLiked ? "heart.fill" : "heart")
                        .font(.title2)
                        .foregroundStyle(quote.isLiked ? .pink : .white.opacity(0.75))
                }
                
                Button {
                    UIPasteboard.general.string = "“\(quote.text)” - \(quote.author)"
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: 480)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(white: 0.13))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(accentColor.opacity(0.4), lineWidth: 1)
                )
        )
        .onTapGesture(count: 2) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                quote.isLiked = true
            }
        }
    }
}