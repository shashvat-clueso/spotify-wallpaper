import XCTest
@testable import SpotifyWallpaper

final class HistorySlotTests: XCTestCase {
    private func entry(_ id: String, track: String, at seconds: Double, template: String = "t") -> HistoryEntry {
        var e = HistoryEntry(json: ["id": id, "month": "2026-12"])!
        e.trackID = track
        e.templateID = template
        e.timestamp = seconds * 1000
        return e
    }

    private func slot(_ track: String, at seconds: Double, current: String?, _ entries: [HistoryEntry],
                      template: String = "t") -> HistoryStore.Slot {
        HistoryStore.slot(trackID: track, templateID: template, now: seconds * 1000, current: current, entries: entries)
    }

    func testRerenderDuringTheSamePlayKeepsItsSlot() {
        let a = entry("a", track: "A", at: 0)
        XCTAssertEqual(slot("A", at: 200, current: "a", [a]), .init(reuse: "a", drop: nil))
    }

    func testAListenedSongIsKeptWhenTheNextOneStarts() {
        let a = entry("a", track: "A", at: 0)
        XCTAssertEqual(slot("B", at: 180, current: "a", [a]), .init(reuse: nil, drop: nil))
    }

    func testASongLeftWithinSecondsIsDropped() {
        let a = entry("a", track: "A", at: 0)
        XCTAssertEqual(slot("B", at: 5, current: "a", [a]), .init(reuse: nil, drop: "a"))
    }

    func testComingBackToASongSoonReusesItsSlot() {
        // A played a minute, B flashed by for 5 s, then A again (a skip back, or the player flickering)
        let entries = [entry("a", track: "A", at: 0), entry("b", track: "B", at: 60)]
        XCTAssertEqual(slot("A", at: 65, current: "b", entries), .init(reuse: "a", drop: "b"))
    }

    func testReplayingASongMuchLaterIsANewPlay() {
        let entries = [entry("a", track: "A", at: 0), entry("b", track: "B", at: 200)]
        XCTAssertEqual(slot("A", at: 3600, current: "b", entries), .init(reuse: nil, drop: nil))
    }

    func testAnotherTemplateIsItsOwnEntry() {
        let a = entry("a", track: "A", at: 0)
        XCTAssertEqual(slot("A", at: 100, current: "a", [a], template: "other"), .init(reuse: nil, drop: nil))
    }
}
