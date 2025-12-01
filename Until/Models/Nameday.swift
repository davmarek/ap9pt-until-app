import Foundation

struct Nameday: Decodable, Identifiable {
    var id: String { date }
    let date: String // Format: "MM-dd"
    let names: [String]
}
