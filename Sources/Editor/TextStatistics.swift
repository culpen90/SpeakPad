import Foundation

struct TextStatistics: Equatable {
    let wordCount: Int
    let characterCount: Int

    init(wordCount: Int, characterCount: Int) {
        self.wordCount = wordCount
        self.characterCount = characterCount
    }

    init(text: String) {
        var words = 0
        text.enumerateSubstrings(
            in: text.startIndex..<text.endIndex,
            options: [.byWords, .substringNotRequired]
        ) { _, _, _, _ in
            words += 1
        }

        wordCount = words
        characterCount = text.count
    }

    var summary: String {
        "\(wordCount) \(wordCount == 1 ? "word" : "words") • "
            + "\(characterCount) \(characterCount == 1 ? "character" : "characters")"
    }
}
