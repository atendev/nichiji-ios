#if SCREENSHOTS
import Foundation

/*--------------------------------seed----------------------------------------*/

/// Fills the in-memory store with a learner 42 days in, using the store calls the app itself makes.
struct ScreenshotSeed {
    static let todayKanji = "学"
    static let studyDays = 42
    static let historyCount = 140
    static let declaredCount = 20
    static let dueCount = 14
    private static let knownCount = 45
    private static let familiarEnd = 105

    let learnerStore: any LearnerStore
    let contentStore: any KanjiContentStore
    let clock: FixedDayProvider

    func run() async throws {
        let ids = try seededKanjiIDs()
        for (position, id) in ids.prefix(Self.historyCount).enumerated() {
            try await recordHistory(kanjiID: id, position: position)
        }
        // Staggered from tomorrow, so none of them join today's due reviews.
        try await learnerStore.declareKnown(Set(ids.dropFirst(Self.historyCount)), at: day(offset: 1))
        _ = try await learnerStore.createAssignment(
            calendarDay: clock.calendarDay(for: clock.now),
            kanjiID: Self.todayKanji,
            assignedAt: clock.now
        )
    }

    /// N5 first, then N4, then the rest, each in list order, without today's kanji.
    private func seededKanjiIDs() throws -> [String] {
        let ordered = try contentStore.indexEntries()
            .filter { $0.id != Self.todayKanji }
            .sorted { (Self.rank($0), $0.listIndex) < (Self.rank($1), $1.listIndex) }
        return Array(ordered.prefix(Self.historyCount + Self.declaredCount).map(\.id))
    }

    private static func rank(_ entry: KanjiIndexEntry) -> Int {
        switch entry.jlptLevel {
        case .n5: 0
        case .n4: 1
        default: 2
        }
    }

    /// One answer per kanji, spread so every one of the 42 days before today has a study entry.
    private func recordHistory(kanjiID: String, position: Int) async throws {
        let daysAgo = Self.studyDays - position * Self.studyDays / Self.historyCount
        let reviewedAt = day(offset: -daysAgo).addingTimeInterval(8.5 * 3600)
        let (answer, outcome) = verdict(position: position)
        try await learnerStore.recordReview(
            kanjiID: kanjiID,
            answer: answer,
            outcome: outcome,
            reviewedAt: reviewedAt,
            calendarDay: clock.calendarDay(for: reviewedAt)
        )
    }

    /// The oldest kanji are known, the middle ones familiar, and the newest still learning, with the first 14 of those due today.
    private func verdict(position: Int) -> (ReviewAnswer, ReviewOutcome) {
        switch position {
        case ..<Self.knownCount:
            return (.gotIt, ReviewOutcome(stage: .known, nextReviewAt: nil))
        case ..<Self.familiarEnd:
            return (.gotIt, ReviewOutcome(stage: .familiar, nextReviewAt: day(offset: 2 + position % 5)))
        default:
            let isDue = position < Self.familiarEnd + Self.dueCount
            let answer: ReviewAnswer = position % 3 == 0 ? .forgotIt : .gotIt
            return (answer, ReviewOutcome(stage: .learning, nextReviewAt: day(offset: isDue ? 0 : 1)))
        }
    }

    /// Start of the day the given number of days from the fixed today.
    private func day(offset: Int) -> Date {
        let start = clock.calendar.startOfDay(for: clock.now)
        return clock.calendar.date(byAdding: .day, value: offset, to: start) ?? start
    }
}
#endif
