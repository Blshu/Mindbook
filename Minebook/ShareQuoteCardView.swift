//
//  ShareQuoteCardView.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI

// 이미지로 렌더링될 공유 전용 카드 뷰
struct ShareQuoteCardView: View {
    let text: String
    let author: String
    let bookTitle: String
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(bookTitle)
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(accentColor.opacity(0.3)))
                    .foregroundStyle(accentColor)
                
                Spacer()
            }
            
            Spacer()
            
            Text("“\(text)”")
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .foregroundStyle(.white)
            
            Text("- \(author) -")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
            
            Spacer()
            
            Text("Mindbook")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(32)
        .frame(width: 340, height: 440) // 고정 비율(정사각~세로형)로 깔끔하게 출력
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(white: 0.11))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(accentColor.opacity(0.5), lineWidth: 1.5)
                )
        )
    }
}

// SwiftUI View를 UIImage로 변환하는 헬퍼
@MainActor
enum QuoteImageExporter {
    static func renderImage(quote: Quote, bookTitle: String, accentColor: Color) -> Image? {
        let cardView = ShareQuoteCardView(
            text: quote.text,
            author: quote.author,
            bookTitle: bookTitle,
            accentColor: accentColor
        )
        
        let renderer = ImageRenderer(content: cardView)
        renderer.scale = 3.0 // 레티나 고해상도(3x) 렌더링!
        
        guard let uiImage = renderer.uiImage else { return nil }
        return Image(uiImage: uiImage)
    }
}