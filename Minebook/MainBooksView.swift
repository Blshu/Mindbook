import SwiftUI
import SwiftData

struct MainBooksView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \QuoteBook.title) private var books: [QuoteBook]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 24) {
                    ForEach(books) { book in
                        QuoteBookCardItem(book: book)
                    }
                }
                .padding(20)
            }
            .navigationTitle("명언집")
            .background(Color.black.ignoresSafeArea())
            .onAppear {
                SampleDataLoader.seedIfNeeded(
                    modelContext: modelContext,
                    isBooksEmpty: books.isEmpty
                )
            }
        }
    }
}
