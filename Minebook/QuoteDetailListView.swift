import SwiftUI
import SwiftData
import ActivityKit
import WidgetKit

struct QuoteDetailListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    
    let book: QuoteBook
    @State private var currentIndex = 0
    @State private var currentActivity: Activity<ReadingActivityAttributes>?
    @State private var isShowingAddQuote = false
    @State private var isShowingReorderSheet = false
    @State private var viewWidth: CGFloat = 0
    
    private var itemsPerPage: Int {
        viewWidth >= 850 ? 2 : 1
    }
    
    private var pagedQuotes: [[(offset: Int, element: Quote)]] {
        let enumerated = Array(book.sortedQuotes.enumerated())
        return stride(from: 0, to: enumerated.count, by: itemsPerPage).map { startIndex in
            Array(enumerated[startIndex..<min(startIndex + itemsPerPage, enumerated.count)])
        }
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                book.accentColor.opacity(0.18)
                    .ignoresSafeArea()
                
                if book.sortedQuotes.isEmpty {
                    emptyStateView
                } else {
                    pagerContentView
                }
            }
            .onAppear {
                viewWidth = geo.size.width
                saveReadingProgress()
            }
            .onChange(of: geo.size.width) { newWidth in
                let oldItemsPerPage = itemsPerPage
                viewWidth = newWidth
                let newItemsPerPage = newWidth >= 850 ? 2 : 1
                
                if oldItemsPerPage != newItemsPerPage {
                    let currentFirstQuoteIndex = currentIndex * oldItemsPerPage
                    currentIndex = currentFirstQuoteIndex / newItemsPerPage
                }
            }
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingAddQuote = true
                } label: {
                    Image(systemName: "plus")
                        .fontWeight(.semibold)
                }
            }
        }
        .sheet(isPresented: $isShowingAddQuote) {
            AddQuoteSheet(book: book)
        }
        .sheet(isPresented: $isShowingReorderSheet) {
            ReorderQuotesSheet(book: book)
        }
        .onChange(of: currentIndex) { _ in
            updateLiveActivity()
            saveReadingProgress()
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background || newPhase == .inactive {
                if currentActivity == nil {
                    startLiveActivity()
                } else {
                    updateLiveActivity()
                }
            } else if newPhase == .active {
                endLiveActivity()
            }
        }
        .onDisappear {
            endLiveActivity()
        }
    }
    
    // MARK: - 분리된 서브 뷰 (컴파일러 타입 추론 부하 방지)
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "quote.bubble")
                .font(.system(size: 44))
                .foregroundStyle(book.accentColor)
            
            Text("아직 담긴 명언이 없어요")
                .font(.headline)
                .foregroundStyle(.white)
            
            Button {
                isShowingAddQuote = true
            } label: {
                Label("첫 명언 추가하기", systemImage: "plus")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(book.accentColor))
                    .foregroundStyle(.white)
            }
        }
    }
    
    private var pagerContentView: some View {
        VStack(spacing: 16) {
            Text(pageIndicatorText)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(.ultraThinMaterial))
            
            TabView(selection: $currentIndex) {
                ForEach(Array(pagedQuotes.enumerated()), id: \.offset) { pageIndex, pageItems in
                    pageRowView(pageItems: pageItems)
                        .padding(.horizontal, 24)
                        .tag(pageIndex)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .padding(.vertical, 16)
    }
    
    @ViewBuilder
    private func pageRowView(pageItems: [(offset: Int, element: Quote)]) -> some View {
        HStack(spacing: 20) {
            ForEach(pageItems, id: \.element.id) { item in
                DetailQuoteCard(
                    quote: item.element,
                    bookTitle: book.title,
                    accentColor: book.accentColor,
                    onReorder: {
                        isShowingReorderSheet = true
                    },
                    onDelete: {
                        deleteQuote(item.element, at: item.offset)
                    }
                )
            }
            
            if itemsPerPage == 2 && pageItems.count == 1 {
                Color.clear
                    .frame(maxWidth: .infinity, maxHeight: 480)
            }
        }
    }
    
    // MARK: - 진행률 및 삭제 로직
    private var pageIndicatorText: String {
        let total = book.sortedQuotes.count
        guard total > 0 else { return "0 / 0" }
        
        if itemsPerPage == 1 {
            return "\(min(currentIndex + 1, total)) / \(total)"
        } else {
            let start = min(currentIndex * 2 + 1, total)
            let end = min(start + 1, total)
            return start == end ? "\(start) / \(total)" : "\(start)-\(end) / \(total)"
        }
    }
    
    private func deleteQuote(_ quote: Quote, at index: Int) {
        withAnimation {
            if let idx = book.quotes.firstIndex(where: { $0.id == quote.id }) {
                book.quotes.remove(at: idx)
            }
            modelContext.delete(quote)
            
            let newPageCount = Int(ceil(Double(book.sortedQuotes.count) / Double(itemsPerPage)))
            if currentIndex >= newPageCount {
                currentIndex = max(0, newPageCount - 1)
            }
        }
    }
    
    // MARK: - Live Activity (Dynamic Island)
    private func startLiveActivity() {
            let quotes = book.sortedQuotes
            guard ActivityAuthorizationInfo().areActivitiesEnabled,
                  !quotes.isEmpty,
                  currentIndex < quotes.count else { return }
            
            let attributes = ReadingActivityAttributes(
                bookTitle: book.title,
                colorName: book.colorName
            )
            let contentState = ReadingActivityAttributes.ContentState(
                currentIndex: currentIndex + 1,
                totalCount: quotes.count,
                currentQuote: quotes[currentIndex].text
            )
            
            do {
                let content = ActivityContent(state: contentState, staleDate: nil)
                currentActivity = try Activity.request(
                    attributes: attributes,
                    content: content,
                    pushType: nil
                )
            } catch {
                print("Live Activity 시작 실패: \(error.localizedDescription)")
            }
        }
        
        private func updateLiveActivity() {
            let quotes = book.sortedQuotes
            guard let activity = currentActivity,
                  !quotes.isEmpty,
                  currentIndex < quotes.count else { return }
            
            let updatedState = ReadingActivityAttributes.ContentState(
                currentIndex: currentIndex + 1,
                totalCount: quotes.count,
                currentQuote: quotes[currentIndex].text
            )
            
            Task {
                let content = ActivityContent(state: updatedState, staleDate: nil)
                await activity.update(content)
            }
        }
    
    private func endLiveActivity() {
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }
    private func saveReadingProgress() {
        let quotes = book.sortedQuotes
        guard !quotes.isEmpty else { return }
        book.lastReadIndex = min((currentIndex + 1) * itemsPerPage, quotes.count)
        book.lastReadDate = .now
        try? modelContext.save()
    }
}

// MARK: - 개별 명언 카드 뷰
struct DetailQuoteCard: View {
    @Bindable var quote: Quote
    let bookTitle: String
    let accentColor: Color
    var onReorder: () -> Void
    var onDelete: () -> Void
    @State private var isShowingDeleteAlert = false
    
    var body: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 4)
            
            Text("“\(quote.text)”")
                .font(.title3.bold())
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .minimumScaleFactor(0.75)
                .foregroundStyle(.white)
            
            Text("- \(quote.author) -")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
            
            Spacer(minLength: 4)
            
            HStack(spacing: 24) {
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
                
                if let renderedImage = QuoteImageExporter.renderImage(
                    quote: quote,
                    bookTitle: bookTitle,
                    accentColor: accentColor
                ) {
                    ShareLink(
                        item: renderedImage,
                        preview: SharePreview(
                            "“\(quote.text)”",
                            image: renderedImage
                        )
                    ) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }
                
                Button {
                    isShowingDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .font(.title3)
                        .foregroundStyle(.red.opacity(0.8))
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, maxHeight: 480)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(white: 0.13))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(accentColor.opacity(0.4), lineWidth: 1)
                )
        )
        .padding(.vertical, 4)
        .contextMenu {
            Button {
                onReorder()
            } label: {
                Label("명언 순서 변경", systemImage: "arrow.up.arrow.down")
            }
            
            Divider()
            
            Button(role: .destructive) {
                isShowingDeleteAlert = true
            } label: {
                Label("이 명언 삭제", systemImage: "trash")
            }
        }
        .onTapGesture(count: 2) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                quote.isLiked = true
            }
        }
        .alert("이 명언을 삭제할까요?", isPresented: $isShowingDeleteAlert) {
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                onDelete()
            }
        }
    }
}
