import SwiftUI
import SwiftData

struct QuoteBookCardItem: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var book: QuoteBook
    @State private var isShowingEditSheet = false
    @State private var isShowingDeleteAlert = false
    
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
            .contextMenu {
                Button {
                    isShowingEditSheet = true
                } label: {
                    Label("명언집 수정", systemImage: "pencil")
                }
                
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        book.isFavorite.toggle()
                    }
                } label: {
                    Label(
                        book.isFavorite ? "즐겨찾기 해제" : "즐겨찾기 추가",
                        systemImage: book.isFavorite ? "star.slash" : "star.fill"
                    )
                }
                
                Divider()
                
                Button(role: .destructive) {
                    isShowingDeleteAlert = true
                } label: {
                    Label("명언집 삭제", systemImage: "trash")
                }
            }
            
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
        .sheet(isPresented: $isShowingEditSheet) {
            EditQuoteBookSheet(book: book)
        }
        .alert("‘\(book.title)’ 명언집을 삭제할까요?", isPresented: $isShowingDeleteAlert) {
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                withAnimation {
                    modelContext.delete(book)
                }
            }
        } message: {
            Text("포함된 \(book.quotes.count)개의 명언도 함께 삭제되며 되돌릴 수 없어요.")
        }
    }
}
