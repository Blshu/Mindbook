//
//  FavoritesView.swift
//  Minebook
//
//  Created by 블슈 on 11/29/26.
//


import SwiftUI
import SwiftData

struct FavoritesView: View {
    // SwiftData에서 조건에 맞는 데이터만 바로 필터링!
    @Query(filter: #Predicate<QuoteBook> { $0.isFavorite }, sort: \QuoteBook.title)
    private var favoriteBooks: [QuoteBook]
    
    @Query(filter: #Predicate<Quote> { $0.isLiked })
    private var likedQuotes: [Quote]
    
    var body: some View {
        NavigationStack {
            List {
                // 섹션 1: 즐겨찾기한 명언집
                Section("명언집") {
                    if favoriteBooks.isEmpty {
                        Text("즐겨찾기한 명언집이 없어요.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(favoriteBooks) { book in
                            NavigationLink {
                                QuoteDetailListView(book: book)
                            } label: {
                                HStack(spacing: 12) {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(book.accentColor.gradient)
                                        .frame(width: 36, height: 36)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(book.title)
                                            .font(.headline)
                                        Text("\(book.quotes.count)개의 문장")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .swipeActions(edge: .trailing) {
                                Button {
                                    book.isFavorite = false
                                } label: {
                                    Label("해제", systemImage: "star.slash")
                                }
                                .tint(.orange)
                            }
                        }
                    }
                }
                
                // 섹션 2: 하트 누른 개별 명언
                Section("명언") {
                    if likedQuotes.isEmpty {
                        Text("좋아요를 누른 명언이 없어요.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(likedQuotes) { quote in
                            VStack(alignment: .leading, spacing: 6) {
                                Text("“\(quote.text)”")
                                    .font(.body.weight(.medium))
                                Text("- \(quote.author)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                            .swipeActions(edge: .trailing) {
                                Button {
                                    quote.isLiked = false
                                } label: {
                                    Label("해제", systemImage: "heart.slash")
                                }
                                .tint(.pink)
                            }
                        }
                    }
                }
            }
            .navigationTitle("즐겨찾기")
        }
    }
}