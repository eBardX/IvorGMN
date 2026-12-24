// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorGMN
import Testing

struct GMNParserDiagnosticTests {
}

// MARK: -

extension GMNParserDiagnosticTests {
    @Test
    func equatable() {
        let a = GMNParser.Diagnostic.vestigialCount("c<3>")
        let b = GMNParser.Diagnostic.vestigialCount("c<3>")
        let c = GMNParser.Diagnostic.vestigialCount("_<4>")

        #expect(a == b)
        #expect(a != c)
        #expect(a != GMNParser.Diagnostic.unrecognizedEscape("\\t"))
    }

    @Test
    func message_unrecognizedEscape() {
        #expect(GMNParser.Diagnostic.unrecognizedEscape("\\t").message.contains("\\t"))
    }

    @Test
    func message_vestigialCount() {
        #expect(GMNParser.Diagnostic.vestigialCount("c<3>").message.contains("c<3>"))
    }

    @Test
    func message_zeroDuration() {
        #expect(GMNParser.Diagnostic.zeroDuration("c*0/4").message.contains("c*0/4"))
    }

    @Test
    func parse_emptyWhenNoneApply() throws {
        let (_, diagnostics) = try GMNParser().parse(Data("[ c d e ]".utf8))

        #expect(diagnostics.isEmpty)
    }

    @Test
    func parse_unrecognizedEscapeInTablatureFret() throws {
        let (_, diagnostics) = try GMNParser().parse(Data("[ s1:a\\:b: ]".utf8))

        #expect(diagnostics == [.unrecognizedEscape("\\:")])
    }

    @Test
    func parse_unrecognizedEscapeInTagParameterString() throws {
        let (_, diagnostics) = try GMNParser().parse(Data("[ \\mark<\"a\\tb\"> c ]".utf8))

        #expect(diagnostics == [.unrecognizedEscape("\\t")])
    }

    @Test
    func parse_unrecognizedEscapeInVariableString() throws {
        let (_, diagnostics) = try GMNParser().parse(Data("$title = \"a\\tb\"; [ c ]".utf8))

        #expect(diagnostics == [.unrecognizedEscape("\\t")])
    }

    @Test
    func parse_vestigialCountOnNote() throws {
        let (_, diagnostics) = try GMNParser().parse(Data("[ c<3> ]".utf8))

        #expect(diagnostics == [.vestigialCount("c<3>")])
    }

    @Test
    func parse_vestigialCountOnRest() throws {
        let (_, diagnostics) = try GMNParser().parse(Data("[ _<4> ]".utf8))

        #expect(diagnostics == [.vestigialCount("_<4>")])
    }

    @Test(arguments: ["c*0/4", "c*0", "c*1/0", "c/0", "c*0ms", "c*0/4.", "_*0/4", "s1:3:*0/4"])
    func parse_zeroDuration(_ token: String) throws {
        let (score, diagnostics) = try GMNParser().parse(Data("[ \(token) ]".utf8))
        let duration: GMNDuration? = switch score.voices[0].symbols.first {
        case let .note(note):
            note.duration

        case let .rest(rest):
            rest.duration

        case let .tablature(tablature):
            tablature.duration

        default:
            try #require(nil)
        }

        #expect(duration == nil)
        #expect(diagnostics == [.zeroDuration(token)])
    }
}
