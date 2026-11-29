import SwiftUI
import SwiftData

struct MainBooksView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \QuoteBook.title) private var books: [QuoteBook]
    @Query private var allQuotes: [Quote]
    
    @State private var isShowingAddSheet = false
    @State private var searchText = ""
    
    // 1. 검색어와 일치하는 명언집 필터링
    private var filteredBooks: [QuoteBook] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return books }
        
        return books.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.subtitle.localizedCaseInsensitiveContains(query)
        }
    }
    
    // 2. 검색어와 일치하는 개별 명언(본문 + 저자) 필터링
    private var filteredQuotes: [Quote] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        
        return allQuotes.filter {
            $0.text.localizedCaseInsensitiveContains(query) ||
            $0.author.localizedCaseInsensitiveContains(query)
        }
    }
    
    private var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        
                        TextField("명언집, 문장, 저자 검색", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(white: 0.14))
                    )
                    if !isSearching {
                        // 평소 화면: 전체 명언집 카드 목록
                        ForEach(books) { book in
                            QuoteBookCardItem(book: book)
                        }
                    } else if filteredBooks.isEmpty && filteredQuotes.isEmpty {
                        // 검색 결과 없을 때
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 36))
                                .foregroundStyle(.secondary)
                            Text("‘\(searchText)’에 대한 검색 결과가 없어요")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 80)
                    } else {
                        // 검색 결과 1: 일치하는 명언집
                        if !filteredBooks.isEmpty {
                            Text("명언집 (\(filteredBooks.count))")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            
                            ForEach(filteredBooks) { book in
                                QuoteBookCardItem(book: book)
                            }
                        }
                        
                        // 검색 결과 2: 일치하는 개별 명언
                        if !filteredQuotes.isEmpty {
                            Text("명언 (\(filteredQuotes.count))")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                                .padding(.top, filteredBooks.isEmpty ? 0 : 8)
                            
                            ForEach(filteredQuotes) { quote in
                                SearchQuoteResultRow(quote: quote)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .defaultScrollAnchor(.top)
            .navigationTitle("명언집")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                AddQuoteBookSheet()
            }
            .onAppear {
                SampleDataLoader.seedIfNeeded(
                    modelContext: modelContext,
                    isBooksEmpty: books.isEmpty
                )
            }
        }
    }
}

// 검색 결과에 뜨는 개별 명언 카드
private struct SearchQuoteResultRow: View {
    @Bindable var quote: Quote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let book = quote.book {
                NavigationLink {
                    QuoteDetailListView(book: book)
                } label: {
                    Text(book.title)
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(book.accentColor.opacity(0.3)))
                        .foregroundStyle(book.accentColor)
                }
                .buttonStyle(.plain)
            }
            
            Text("“\(quote.text)”")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
            
            HStack {
                Text("- \(quote.author)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        quote.isLiked.toggle()
                    }
                } label: {
                    Image(systemName: quote.isLiked ? "heart.fill" : "heart")
                        .foregroundStyle(quote.isLiked ? .pink : .secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(white: 0.13))
        )
    }
}
