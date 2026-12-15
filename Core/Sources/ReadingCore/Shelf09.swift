import Foundation

/// The rules of version 0.9: stars that never drop by a tap, and a short sign for each store.

/// What a tap on a star does. The tapped star becomes the rating, also when it already is the rating
/// (before 0.9 a tap on the current star took one star away). Only "Clear" removes the stars.
public enum StarRule {
    /// The rating after a tap on star `star` (1...5), whatever the rating was.
    public static func tap(_ star: Int, current: Int) -> Int { min(5, max(1, star)) }
    /// The rating after "Clear": no stars.
    public static let cleared = 0
}

extension BookStore {
    /// The store's sign in its dot under a cover: a letter or two, never the same for two stores.
    public var short: String {
        switch self {
        case .apple: return "A"
        case .kobo: return "Ko"
        case .kindle: return "Ki"
        case .own: return "F"
        }
    }

    /// The order of the stores in the shelf's key line.
    public static let keyOrder: [BookStore] = [.apple, .kobo, .kindle, .own]
}
