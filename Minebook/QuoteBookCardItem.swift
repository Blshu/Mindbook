import SwiftUI
import SwiftData

struct QuoteBookCardItem: View {
    @Bindable var book: QuoteBook
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            NavigationLink {
                QuoteDetailListView(book: book)
            } label: {
                VStack(alignment: .leading, spacing: 12) {
                    Spacer()
                    
                    Text(book.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                    
                    Text("\(book.quotes.count)개의 문장 · \(book.subtitle)")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: 220, alignment: .bottomLeading)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(book.accentColor.gradient)
                )
            }
            .buttonStyle(.plain)
            
            HStack {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        book.isFavorite.toggle()
                    }
                } label: {
                    Label(
                        book.isFavorite ? "즐겨찾기됨" : "즐겨찾기 추가",
                        systemImage: book.isFavorite ? "star.fill" : "star"
                    )
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(book.isFavorite ? .yellow : .secondary)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(Capsule().fill(Color(white: 0.15)))
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding(.horizontal, 4)
        }
    }
}
