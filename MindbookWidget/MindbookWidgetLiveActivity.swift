import ActivityKit
import WidgetKit
import SwiftUI

struct MindbookWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ReadingActivityAttributes.self) { context in
            // 1. 잠금 화면 & 알림 배너 UI
            let progress = Double(context.state.currentIndex) / Double(max(context.state.totalCount, 1))
            let themeColor = color(from: context.attributes.colorName)
            
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(context.attributes.bookTitle, systemImage: "book.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(themeColor)
                    
                    Spacer()
                    
                    Text("\(context.state.currentIndex) / \(context.state.totalCount)")
                        .font(.caption.monospacedDigit().bold())
                        .foregroundStyle(.secondary)
                }
                
                Text("“\(context.state.currentQuote)”")
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                
                ProgressView(value: progress)
                    .tint(themeColor)
            }
            .padding(16)
            .activityBackgroundTint(Color(white: 0.12))
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            // 2. 다이나믹 아일랜드 UI
            let progress = Double(context.state.currentIndex) / Double(max(context.state.totalCount, 1))
            let themeColor = color(from: context.attributes.colorName)
            
            return DynamicIsland {
                // Expanded 영역 시작
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.bookTitle, systemImage: "book.fill")
                        .font(.caption.bold())
                        .foregroundStyle(themeColor)
                        .lineLimit(1)
                        .padding(.leading, 8)
                        .padding(.top, 4)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.currentIndex)/\(context.state.totalCount)")
                        .font(.caption.monospacedDigit().bold())
                        .foregroundStyle(.white)
                        .padding(.trailing, 8)
                        .padding(.top, 4)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("“\(context.state.currentQuote)”")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.9))
                            .lineLimit(1)
                        
                        ProgressView(value: progress)
                            .tint(themeColor)
                            .scaleEffect(x: 1, y: 0.85, anchor: .center)
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 6)
                }
            } compactLeading: { // <-- Expanded 닫는 '}' 바로 뒤에 이어서 붙어야 함!
                Image(systemName: "book.fill")
                    .foregroundStyle(themeColor)
                    .padding(.leading, 4)
            } compactTrailing: {
                Text("\(context.state.currentIndex)/\(context.state.totalCount)")
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundStyle(.white)
                    .padding(.trailing, 4)
            } minimal: {
                Image(systemName: "book.fill")
                    .foregroundStyle(themeColor)
            }
        }
    }
    
    private func color(from name: String) -> Color {
        switch name {
        case "indigo": return .indigo
        case "teal": return .teal
        case "pink": return .pink
        case "orange": return .orange
        default: return .blue
        }
    }
}
