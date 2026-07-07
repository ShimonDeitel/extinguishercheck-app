import Foundation

struct ExtinguisherEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var location: String
    var lastChecked: String
    var expiryDate: Date
    var type: String
    var createdAt: Date

    init(id: UUID = UUID(), location: String = "", lastChecked: String = "", expiryDate: Date = Date(), type: String = "", createdAt: Date = Date()) {
        self.id = id
        self.location = location
        self.lastChecked = lastChecked
        self.expiryDate = expiryDate
        self.type = type
        self.createdAt = createdAt
    }
}
