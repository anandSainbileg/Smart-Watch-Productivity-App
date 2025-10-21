import SwiftUI

struct GamificationManager {
    @AppStorage("points") static var points: Int = 0

    static func addPoints(_ value: Int) {
        points += value
    }
}
