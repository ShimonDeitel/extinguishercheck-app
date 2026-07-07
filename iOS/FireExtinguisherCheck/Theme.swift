import SwiftUI

/// fire-engine red with a warm cream accent
enum Theme {
    static let primary = Color(red: 0.549, green: 0.114, blue: 0.114)
    static let accent = Color(red: 0.961, green: 0.816, blue: 0.663)
    static let background = Color(.systemBackground)
    static let cardBackground = Color(.secondarySystemBackground)
    static let titleFont = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let headingFont = Font.system(.headline, design: .rounded).weight(.semibold)
    static let bodyFont = Font.system(.body, design: .rounded)
}
