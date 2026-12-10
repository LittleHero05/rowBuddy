import Foundation

struct Project: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    /// Rows finished so far (tap + after finishing a row). 0 = not started.
    var currentRow: Int = 0
    /// Manual counter, used only when no increase schedule is set.
    var increments: Int = 0
    /// Increase schedule: an increase row every N rows (nil = no schedule).
    var increaseEvery: Int? = nil
    /// Row of the first increase (defaults to increaseEvery + 1).
    var firstIncreaseRow: Int? = nil
    /// Optional total number of increases in the pattern.
    var totalIncreases: Int? = nil
    /// Path to a pattern file or folder.
    var patternPath: String? = nil
    var accumulatedSeconds: TimeInterval = 0
    /// Non-nil while the timer is running.
    var timerStartedAt: Date? = nil
    var lastOpened: Date = Date()

    init(name: String) { self.name = name }

    // MARK: Increase schedule

    var hasIncreaseSchedule: Bool { (increaseEvery ?? 0) > 0 }

    private var schedule: (every: Int, first: Int, total: Int?)? {
        guard let every = increaseEvery, every > 0 else { return nil }
        return (every, max(1, firstIncreaseRow ?? every + 1), totalIncreases)
    }

    /// Number of increase rows reached so far, including the current row.
    var increasesReached: Int {
        guard let s = schedule, currentRow >= s.first else { return 0 }
        let reached = (currentRow - s.first) / s.every + 1
        return s.total.map { min($0, reached) } ?? reached
    }

    /// True when the current row is an increase row.
    var isIncreaseRow: Bool {
        guard let s = schedule, currentRow >= s.first else { return false }
        let offset = currentRow - s.first
        guard offset % s.every == 0 else { return false }
        return s.total.map { offset / s.every < $0 } ?? true
    }

    /// True when the next row to work is an increase row (e.g. counter at 40, increase on 41).
    var isIncreaseNext: Bool { rowsUntilNextIncrease == 1 }

    /// Rows until the next increase row; nil if there's no schedule or all increases are done.
    var rowsUntilNextIncrease: Int? {
        guard let s = schedule else { return nil }
        if currentRow < s.first { return s.first - currentRow }
        let doneIndex = (currentRow - s.first) / s.every   // index of the last increase reached
        if let total = s.total, doneIndex + 1 >= total { return nil }
        return s.first + (doneIndex + 1) * s.every - currentRow
    }

    /// Value shown in the Increments card.
    var incrementsDisplay: Int { hasIncreaseSchedule ? increasesReached : increments }

    /// First few increase rows, for previews (e.g. "11, 21, 31").
    func upcomingIncreaseRows(limit: Int = 4) -> [Int] {
        guard let s = schedule else { return [] }
        let count = s.total.map { min($0, limit) } ?? limit
        return (0..<count).map { s.first + $0 * s.every }
    }

    // MARK: Timer & pattern

    var isTimerRunning: Bool { timerStartedAt != nil }

    func elapsed(at now: Date = Date()) -> TimeInterval {
        accumulatedSeconds + (timerStartedAt.map { now.timeIntervalSince($0) } ?? 0)
    }

    var patternURL: URL? { patternPath.map { URL(fileURLWithPath: $0) } }

    var patternExists: Bool {
        guard let patternPath else { return false }
        return FileManager.default.fileExists(atPath: patternPath)
    }

    // MARK: Codable (tolerant of older/missing fields)

    private enum CodingKeys: String, CodingKey {
        case id, name, currentRow, increments, increaseEvery, firstIncreaseRow, totalIncreases
        case patternPath, accumulatedSeconds, timerStartedAt, lastOpened
        case repeatEvery // legacy
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Project"
        currentRow = try c.decodeIfPresent(Int.self, forKey: .currentRow) ?? 0
        increments = try c.decodeIfPresent(Int.self, forKey: .increments) ?? 0
        increaseEvery = try c.decodeIfPresent(Int.self, forKey: .increaseEvery)
            ?? c.decodeIfPresent(Int.self, forKey: .repeatEvery)
        firstIncreaseRow = try c.decodeIfPresent(Int.self, forKey: .firstIncreaseRow)
        totalIncreases = try c.decodeIfPresent(Int.self, forKey: .totalIncreases)
        patternPath = try c.decodeIfPresent(String.self, forKey: .patternPath)
        accumulatedSeconds = try c.decodeIfPresent(TimeInterval.self, forKey: .accumulatedSeconds) ?? 0
        timerStartedAt = try c.decodeIfPresent(Date.self, forKey: .timerStartedAt)
        lastOpened = try c.decodeIfPresent(Date.self, forKey: .lastOpened) ?? Date()
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(currentRow, forKey: .currentRow)
        try c.encode(increments, forKey: .increments)
        try c.encodeIfPresent(increaseEvery, forKey: .increaseEvery)
        try c.encodeIfPresent(firstIncreaseRow, forKey: .firstIncreaseRow)
        try c.encodeIfPresent(totalIncreases, forKey: .totalIncreases)
        try c.encodeIfPresent(patternPath, forKey: .patternPath)
        try c.encode(accumulatedSeconds, forKey: .accumulatedSeconds)
        try c.encodeIfPresent(timerStartedAt, forKey: .timerStartedAt)
        try c.encode(lastOpened, forKey: .lastOpened)
    }
}

enum TimeFormat {
    static func string(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }
}
