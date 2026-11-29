import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("명언집", systemImage: "books.vertical.fill") {
                MainBooksView()
            }
            
            Tab("즐겨찾기", systemImage: "star.fill") {
                FavoritesView()
            }
        }
        .preferredColorScheme(.dark)
    }
}
