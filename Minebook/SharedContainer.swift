import Foundation
import SwiftData

enum SharedContainer {
    static var container: ModelContainer = {
        let schema = Schema([QuoteBook.self, Quote.self])
        let config = ModelConfiguration(schema: schema)
        
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("ModelContainer 생성 실패: \(error)")
        }
    }()
}
