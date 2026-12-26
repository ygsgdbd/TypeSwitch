import Foundation

struct AppRulesStore: Codable, Hashable, Sendable {
    private enum CodingKeys: String, CodingKey {
        case v
        case rules
    }

    var v: Int
    var rules: [String: AppRuleRecord]

    init(v: Int = MigrationVersion.current, rules: [String: AppRuleRecord] = [:]) {
        self.v = v
        self.rules = rules
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        v = try container.decode(Int.self, forKey: .v)
        let decodedRules = try container.decode([String: AppRuleRecord].self, forKey: .rules)
        rules = decodedRules.reduce(into: [:]) { result, entry in
            let canonicalBundleId = entry.value.bundleId.isEmpty ? entry.key : entry.value.bundleId
            if entry.key == canonicalBundleId || result[canonicalBundleId] == nil {
                if entry.value.bundleId.isEmpty {
                    result[canonicalBundleId] = AppRuleRecord(
                        bundleId: canonicalBundleId,
                        lastKnownPath: entry.value.lastKnownPath,
                        lastKnownName: entry.value.lastKnownName,
                        strategy: entry.value.strategy,
                        strategyBeforeIgnoring: entry.value.strategyBeforeIgnoring,
                        createdAt: entry.value.createdAt,
                        updatedAt: entry.value.updatedAt
                    )
                } else {
                    result[canonicalBundleId] = entry.value
                }
            }
        }
    }

    mutating func upsertRecord(for appInfo: AppInfo, at date: Date) {
        guard var existingRule = rules[appInfo.bundleId] else {
            rules[appInfo.bundleId] = AppRuleRecord(
                bundleId: appInfo.bundleId,
                lastKnownPath: appInfo.path,
                lastKnownName: appInfo.name,
                strategy: .none,
                createdAt: date,
                updatedAt: date
            )
            return
        }

        guard existingRule.lastKnownPath != appInfo.path || existingRule.lastKnownName != appInfo.name else {
            return
        }

        existingRule.lastKnownPath = appInfo.path
        existingRule.lastKnownName = appInfo.name
        existingRule.updatedAt = date
        rules[appInfo.bundleId] = existingRule
    }
}

struct FallbackRuleStore: Codable, Hashable, Sendable {
    var v: Int
    var strategy: InputMethodStrategy

    init(v: Int = MigrationVersion.current, strategy: InputMethodStrategy = .none) {
        self.v = v
        self.strategy = strategy
    }
}
