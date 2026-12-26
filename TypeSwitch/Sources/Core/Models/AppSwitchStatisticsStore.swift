import Foundation

struct AppSwitchStatisticsStore: Codable, Hashable, Sendable {
    private enum CodingKeys: String, CodingKey {
        case counts
    }

    var counts: [String: Int]

    init(counts: [String: Int] = [:]) {
        self.counts = counts.mapValues { max(0, $0) }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(counts: try container.decode([String: Int].self, forKey: .counts))
    }
}
