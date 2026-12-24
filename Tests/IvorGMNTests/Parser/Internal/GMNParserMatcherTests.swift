// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorGMN
import Testing
import XestiTools

// The matcher is the parser's whole grammar; `GMNParser` only feeds it bytes
// and hands back what it produced. These cases drive it directly, so a
// failure names the grammar rather than the entry point.
struct GMNParserMatcherTests {
}

// MARK: -

extension GMNParserMatcherTests {
    @Test
    func diagnostics_startEmpty() throws {
        let matcher = try matcher("[c]")

        #expect(matcher.diagnostics.isEmpty)
    }

    @Test(arguments: ["[{}]", "[{c,}]", "[{\\stacc}]"])
    func matchScore_chordSegmentWithoutMusicThrows(_ input: String) throws {
        var matcher = try matcher(input)
        let error = #expect(throws: GMNParser.Error.self) {
            _ = try matcher.matchScore()
        }

        guard case .invalidChordSegment = error
        else {
            Issue.record("Expected invalidChordSegment, got \(String(describing: error))")
            return
        }
    }

    @Test
    func matchScore_chordSegmentWithTwoNotesThrows() throws {
        var matcher = try matcher("[{c e}]")
        let symbols: [GMNSymbol] = [.note(makeNote(makePitch(.c))),
                                    .note(makeNote(makePitch(.e)))]

        #expect(throws: GMNParser.Error.invalidChordSegment(symbols)) {
            _ = try matcher.matchScore()
        }
    }

    @Test
    func matchScore_collectsVariablesAndVoices() throws {
        var matcher = try matcher("$x = 1; [c d]")
        let (score, _) = try matcher.matchScore()

        #expect(score.variables.count == 1)
        #expect(score.voices.count == 1)
    }

    @Test(arguments: ["[{c,e]", "[\\slur(c d]", "$x 1; [c]", "$x = 1 [c]", "c", "[c", "{[c]"])
    func matchScore_missingPunctuationThrows(_ input: String) throws {
        var matcher = try matcher(input)
        let error = #expect(throws: GMNParser.Error.self) {
            _ = try matcher.matchScore()
        }

        guard case .tokenizationFailed = error
        else {
            Issue.record("Expected tokenizationFailed, got \(String(describing: error))")
            return
        }
    }

    @Test
    func matchScore_multipleVoices() throws {
        var matcher = try matcher("{[c d], [e f]}")
        let (score, _) = try matcher.matchScore()

        #expect(score.voices.count == 2)
    }

    @Test(arguments: ["[{c,{d,e}}]", "[{\\slur({d,e})}]"])
    func matchScore_nestedChordThrows(_ input: String) throws {
        var matcher = try matcher(input)

        #expect(throws: GMNParser.Error.nestedChord) {
            _ = try matcher.matchScore()
        }
    }

    @Test(arguments: [("[\\staff<99999999999999999999>]",
                       GMNParser.Error.invalidNumber("99999999999999999999")),
                      ("$x = 99999999999999999999; [c]", .invalidNumber("99999999999999999999")),
                      ("[c*99999999999999999999]", .invalidNote("c*99999999999999999999")),
                      ("[_*99999999999999999999]", .invalidRest("_*99999999999999999999")),
                      ("[s1:3:*99999999999999999999]", .invalidTablature("s1:3:*99999999999999999999")),
                      ("[\\slur:99999999999999999999(c)]", .invalidTagIdent("\\slur:99999999999999999999"))])
    func matchScore_overflowingNumberThrows(_ pair: (input: String, expected: GMNParser.Error)) throws {
        // Each number is well formed but too large for the integer it is read
        // into.
        var matcher = try matcher(pair.input)

        #expect(throws: pair.expected) {
            _ = try matcher.matchScore()
        }
    }

    @Test
    func matchScore_trailingGarbageThrows() throws {
        var matcher = try matcher("[c d] )")

        #expect(throws: GMNParser.Error.trailingGarbage) {
            _ = try matcher.matchScore()
        }
    }

    @Test
    func matchSymbolsExhaustively_readsABareSymbolRun() throws {
        var matcher = try matcher("c d e")
        let symbols = try matcher.matchSymbolsExhaustively()

        #expect(symbols.count == 3)
    }

    @Test
    func matchSymbolsExhaustively_trailingGarbageThrows() throws {
        var matcher = try matcher("c d ]")

        #expect(throws: GMNParser.Error.trailingGarbage) {
            _ = try matcher.matchSymbolsExhaustively()
        }
    }
}
