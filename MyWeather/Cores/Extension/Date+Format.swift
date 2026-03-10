
import Foundation

extension Date {
    func hourString() -> String {
        let df = DateFormatter()
        df.dateFormat = "ha"
        return df.string(from: self)
    }
    func weekdayString() -> String {
        let df = DateFormatter()
        df.dateFormat = "EEE"
        return df.string(from: self)
    }
}
