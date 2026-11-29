import WidgetKit
import SwiftUI
import SwiftData

struct QuoteEntry: TimelineEntry {
    let date: Date
    let text: String
    let author: String
    let bookTitle: String
    let accentColor: Color
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(
            date: Date(),
            text: "가장 중요한 것은 눈에 보이지 않아.",
            author: "생텍쥐페리",
            bookTitle: "어린 왕자",
            accentColor: .indigo
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> ()) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> ()) {
        let modelContext = ModelContext(SharedContainer.container)
        let books = (try? modelContext.fetch(FetchDescriptor<QuoteBook>())) ?? []
        
        var allItems: [(Quote, String, Color)] = []
        for book in books {
            for quote in book.quotes {
                allItems.append((quote, book.title, book.accentColor))
            }
        }
        
        var entries: [QuoteEntry] = []
        let currentDate = Date()
        
        if allItems.isEmpty {
            entries.append(placeholder(in: context))
        } else {
            let shuffled = allItems.shuffled().prefix(5)
            for (index, item) in shuffled.enumerated() {
                let entryDate = Calendar.current.date(byAdding: .hour, value: index, to: currentDate)!
                entries.append(QuoteEntry(
                    date: entryDate,
                    text: item.0.text,
                    author: item.0.author,
                    bookTitle: item.1,
                    accentColor: item.2
                ))
            }
        }

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}

struct MindbookWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.bookTitle)
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(entry.accentColor.opacity(0.35)))
                    .foregroundStyle(.white)
                
                Spacer()
            }
            
            Spacer()
            
            Text("“\(entry.text)”")
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .lineLimit(3)
                .minimumScaleFactor(0.85)
            
            Text("- \(entry.author)")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(4)
        .containerBackground(for: .widget) {
            Color(white: 0.11)
        }
    }
}

struct MindbookWidget: Widget {
    let kind: String = "MindbookWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            MindbookWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("오늘의 명언")
        .description("명언집에 저장된 문장을 홈 화면에서 만나보세요.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
