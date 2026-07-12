import Foundation
import SwiftData

@Model
final class Recording {
    var id: UUID
    var title: String
    var fileName: String
    var createdAt: Date
    var duration: TimeInterval

    init(title: String, fileName: String, createdAt: Date = .now, duration: TimeInterval) {
        self.id = UUID()
        self.title = title
        self.fileName = fileName
        self.createdAt = createdAt
        self.duration = duration
    }

    var fileURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }
}
