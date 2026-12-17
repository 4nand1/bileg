import AppKit
import Foundation

func selftest() {
    var failed = false
    func check(_ ok: Bool, _ name: String) {
        print(ok ? "PASS" : "FAIL", name)
        if !ok { failed = true }
    }
    // Tsagaan Sar 2000...2030 (month, day), Janson table 9.
    let newYears = [(2, 6), (2, 24), (2, 13), (2, 2), (2, 21), (2, 9), (1, 30), (2, 18), (2, 8), (2, 25), (2, 14),
                    (2, 3), (2, 22), (2, 11), (1, 31), (2, 19), (2, 9), (2, 27), (2, 16), (2, 5), (2, 24), (2, 12),
                    (2, 2), (2, 21), (2, 10), (3, 1), (2, 18), (2, 7), (2, 26), (2, 14), (2, 3)]
    var wrong: [String] = []
    for (offset, date) in newYears.enumerated() {
        let year = 2000 + offset
        let jd = Lunar.julian(year: year, month: date.0, day: date.1)
        let today = Lunar.day(julian: jd)
        // Day 1 itself can be skipped (2025), leaving the year to open on day 2.
        if !Lunar.startsYear(julian: jd) || today.year != year || today.month != 1 || today.day > 2 {
            wrong.append("\(year): \(today)")
        }
    }
    check(wrong.isEmpty, "Tsagaan Sar 2000-2030 \(wrong.prefix(3))")

    // Leap months, Janson table 7.
    var leaps: [Int: Int] = [:]
    for n in 2900 ... 3600 {
        let name = Lunar.label(month: n)
        if name.leap, (2000 ... 2019).contains(name.year) { leaps[name.year] = name.month }
    }
    check(leaps == [2000: 8, 2003: 4, 2006: 1, 2008: 9, 2011: 6, 2014: 2, 2016: 11, 2019: 7], "leap months 2000-2019")

    // Skipped day numbers in 2012, Janson table 8.
    var seen: [Int: Set<Int>] = [:]
    var doubled: [Int: [Int]] = [:]
    var jd = Lunar.julian(year: 2012, month: 1, day: 1)
    while jd < Lunar.julian(year: 2013, month: 4, day: 1) {
        let day = Lunar.day(julian: jd)
        if day.year == 2012 {
            seen[day.month, default: []].insert(day.day)
            if day.repeated { doubled[day.month, default: []].append(day.day) }
        }
        jd += 1
    }
    let skipped = (1 ... 12).map { month in Set(1 ... 30).subtracting(seen[month] ?? []).sorted() }
    check(skipped == [[20], [13], [17], [11], [14], [6], [9], [2], [6, 29], [], [4, 28], [22]],
          "skipped days 2012 \(skipped)")

    let repeated = (1 ... 12).map { doubled[$0] ?? [] }
    check(repeated == [[4], [8], [], [2], [28], [], [25], [], [20], [], [12], [15]], "repeated days 2012 \(repeated)")
    for (month, day, holiday) in [(3, 1, true), (3, 3, true), (3, 4, false), (2, 28, false)] {
        check((Lunar.holiday(year: 2025, month: month, day: day) == "Цагаан сар") == holiday, "2025-\(month)-\(day) Tsagaan Sar \(holiday)")
    }
    // Government holiday calendar for 2026.
    for (month, day, name) in [(2, 18, "Цагаан сар"), (2, 20, "Цагаан сар"), (5, 31, "Бурхан багшийн Их дүйчэн өдөр"),
                               (11, 10, "Их эзэн Чингис хааны өдөр")] {
        let got = Lunar.holiday(year: 2026, month: month, day: day)
        check(got == name, "2026-\(month)-\(day) \(name) (got \(got ?? "none"))")
    }
    // Independent list: qppstudio.net (2026-2036); 2028 also suray.mn.
    let listed = [(2026, 2, 18), (2027, 2, 7), (2028, 2, 26), (2029, 2, 14), (2030, 2, 3), (2031, 2, 22),
                  (2032, 2, 12), (2033, 1, 31), (2034, 2, 19), (2035, 2, 9), (2036, 2, 28)]
    let off = listed.filter { Lunar.holiday(year: $0.0, month: $0.1, day: $0.2) != "Цагаан сар" || !Lunar.startsYear(julian: Lunar.julian(year: $0.0, month: $0.1, day: $0.2)) }
    check(off.isEmpty, "Tsagaan Sar 2026-2036 vs independent list \(off)")
    check(Lunar.yearName(2026) == "улаан морь", "year name 2026")
    exit(failed ? 1 : 0)
}

let arguments = CommandLine.arguments
if arguments.contains("--selftest") {
    selftest()
} else if let flag = arguments.firstIndex(of: "--snapshot"), arguments.count > flag + 1 {
    MainActor.assumeIsolated { snapshot(to: arguments[flag + 1]) }
} else {
    BilegApp.main()
}
