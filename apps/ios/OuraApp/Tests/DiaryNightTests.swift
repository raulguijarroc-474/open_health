import XCTest
@testable import OuraApp

final class DiaryNightTests: XCTestCase {
    func testCompactNightUsesStagedSleepDuration() throws {
        let raw = #"{"ymd":"2026-10-24","wake_ymd":"2026-10-25","start":"23:30","end":"07:30","in_bed_h":9,"stages_full":[2,1,3,4],"staging_source":"nssa","staging_complete":true}"#
        let night = try JSONDecoder().decode(NightRow.self, from: Data(raw.utf8))
        let report = DayExport(summary: Summary(nights: [night]), day: "2026-10-25", kind: .sleep)
        let url = try report.writeDiaryNight()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let doc = try XCTUnwrap(try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        let sleep = try XCTUnwrap(doc["sleep"] as? [String: Any])
        let metrics = try XCTUnwrap(sleep["metrics"] as? [String: Double])
        XCTAssertEqual(metrics["asleep_min"], 405)
    }

    func testCompactNightOmitsProfileSignalsAndUnknownMinutes() throws {
        let night = try JSONDecoder().decode(NightRow.self, from: Data(#"{"wake_ymd":"2026-10-25","start":"23:30","end":"07:30","in_bed_h":9,"hrv_ms":45}"#.utf8))
        let report = DayExport(summary: Summary(nights: [night]), day: "2026-10-25", kind: .sleep)
        let file = try report.writeDiaryNight()
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let doc = try XCTUnwrap(try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        XCTAssertEqual(Set(doc.keys), ["kind", "day", "timezone", "sleep"])
        let sleep = try XCTUnwrap(doc["sleep"] as? [String: Any])
        XCTAssertNil(sleep["metrics"])
        let bounds = try XCTUnwrap(sleep["night"] as? [String: Any])
        XCTAssertEqual(bounds["wake_ymd"] as? String, "2026-10-25")
        XCTAssertNil(bounds["hrv_ms"])
    }
}
