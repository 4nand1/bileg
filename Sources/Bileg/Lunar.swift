import Foundation

/// The Mongolian lunisolar calendar (Төгсбуянт), following the New Genden rules as set out in
/// Svante Janson, "Tibetan calendar mathematics", https://arxiv.org/abs/1401.6285
enum Lunar {
    struct Day: Equatable {
        let year: Int
        let month: Int
        /// A leap month is inserted before the regular month of the same number.
        let leapMonth: Bool
        let day: Int
        /// The first of two calendar days carrying the same number. Some numbers are skipped instead.
        let repeated: Bool
    }

    // Epoch: 9 April 1747 (Julian day 2359237), true month count 0.
    private static let epoch = 2_359_237
    private static let m0 = 2603.0 / 2828.0, m1 = 167_025.0 / 5656.0, m2 = 11_135.0 / 11_312.0
    private static let s0 = 397.0 / 402.0, s1 = 65.0 / 804.0, s2 = 13.0 / 4824.0
    private static let a0 = 1523.0 / 1764.0, a1 = 253.0 / 3528.0, a2 = 1.0 / 28.0

    /// Both equation tables rise for a quarter turn and mirror for the rest, like a sine.
    private static func table(_ values: [Double], _ argument: Double) -> Double {
        let quarter = values.count - 1
        func at(_ i: Int) -> Double {
            let turn = quarter * 4
            var index = ((i % turn) + turn) % turn
            let sign: Double = index >= turn / 2 ? -1 : 1
            index %= turn / 2
            return sign * values[index > quarter ? turn / 2 - index : index]
        }
        let low = Int(argument.rounded(.down))
        return at(low) + (at(low + 1) - at(low)) * (argument - Double(low))
    }

    /// Julian day on which lunar day `d` of true month `n` ends.
    static func end(_ d: Int, _ n: Int) -> Int {
        let n = Double(n), d = Double(d)
        let mean = n * m1 + d * m2 + m0
        let anomaly = (n * a1 + d * a2 + a0).truncatingRemainder(dividingBy: 1)
        let sun = (n * s1 + d * s2 + s0 - 0.25).truncatingRemainder(dividingBy: 1)
        let moonEquation = table([0, 5, 10, 15, 19, 22, 24, 25], anomaly * 28)
        let sunEquation = table([0, 6, 10, 11], sun * 12)
        return epoch + Int((mean + (moonEquation - sunEquation) / 60).rounded(.down))
    }

    static func label(month n: Int) -> (year: Int, month: Int, leap: Bool) {
        let x = Int((Double(65 * n + 172) / 67).rounded(.up))
        let month = (x - 1) % 12 + 1
        let remainder = (65 * n + 172) % 67
        return ((x - month) / 12 + 1747, month, remainder == 1 || remainder == 2)
    }

    /// Valid for dates after the 1747 epoch.
    static func day(julian jd: Int) -> Day {
        // The calendar day takes the number of the first lunar day that has not ended before it.
        var n = max(0, Int(Double(jd - epoch) / m1) - 1)
        while true {
            for d in 1 ... 30 {
                let last = end(d, n)
                if last >= jd {
                    let name = label(month: n)
                    return Day(year: name.year, month: name.month, leapMonth: name.leap, day: d, repeated: last > jd)
                }
            }
            n += 1
        }
    }

    static func julian(year: Int, month: Int, day: Int) -> Int {
        // Noon UTC of 1 January 2000 is Julian day 2451545.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let base = calendar.date(from: DateComponents(year: 2000, month: 1, day: 1, hour: 12))!
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
        return 2_451_545 + Int((date.timeIntervalSince(base) / 86_400).rounded())
    }

    static func day(year: Int, month: Int, day: Int) -> Day {
        self.day(julian: julian(year: year, month: month, day: day))
    }

    /// True on the first calendar day of a lunar year. Its number is usually 1, but 2 when day 1 is skipped.
    static func startsYear(julian jd: Int) -> Bool { day(julian: jd).year != day(julian: jd - 1).year }

    static let animals = ["хулгана", "үхэр", "бар", "туулай", "луу", "могой", "морь", "хонь", "бич", "тахиа", "нохой", "гахай"]
    private static let colours = ["хөх", "хөхөгчин", "улаан", "улаагчин", "шар", "шарагчин", "цагаан", "цагаагчин", "хар", "харагчин"]

    /// e.g. 2026 → "улаан морь"
    static func yearName(_ year: Int) -> String { "\(colours[(year - 4) % 10]) \(animals[(year - 4) % 12])" }

    /// Public holidays that fall on this day. Naadam is 10-15 July.
    static func holiday(year: Int, month: Int, day: Int) -> String? {
        let jd = julian(year: year, month: month, day: day)
        let lunar = self.day(julian: jd)
        // Tsagaan Sar is the first three days of the lunar year, whatever their numbers are.
        if lunar.month <= 2, (0 ... 2).contains(where: { startsYear(julian: jd - $0) }) { return "Цагаан сар" }
        switch (month, day) {
        case (1, 1): return "Шинэ жил"
        case (3, 8): return "Эмэгтэйчүүдийн өдөр"
        case (6, 1): return "Хүүхдийн баяр"
        case (7, 10 ... 15): return "Үндэсний их баяр наадам"
        case (11, 26): return "Бүгд найрамдах улс тунхагласны өдөр"
        case (12, 29): return "Үндэсний эрх чөлөөний өдөр"
        default: break
        }
        // Of two identically numbered days only the second is the holiday.
        if lunar.leapMonth || lunar.repeated { return nil }
        if lunar.month == 4, lunar.day == 15 { return "Бурхан багшийн Их дүйчэн өдөр" }
        if lunar.month == 10, lunar.day == 1 { return "Их эзэн Чингис хааны өдөр" }
        return nil
    }
}
