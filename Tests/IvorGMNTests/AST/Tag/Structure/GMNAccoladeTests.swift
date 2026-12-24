// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorGMN
import Testing
import XestiTools

struct GMNAccoladeTests {
}

// MARK: -

extension GMNAccoladeTests {
    @Test
    func aStringIdentifierIsDroppedAsInert() throws {
        // `ARAccolade` declares both `getIDString()` and `getIDInt()`
        // (`ARAccolade.h:57–58`), but only the int accessor has a caller
        // (`GRAccolade.cpp:92`), so a string here is inert like any other.
        guard case let .accolade(accolade) = try normalizedTag("[\\accolade<id=\"brace\",range=\"1-2\">]")
        else {
            Issue.record("Expected accolade tag")
            return
        }

        #expect(accolade.id == nil)
        #expect(accolade.range == "1-2")
    }

    @Test
    func canonicalNameIsAccolade() {
        #expect(GMNAccolade(id: 1, range: "1-2").name == makeTagName("accolade"))
    }

    @Test
    func equatable() {
        let a = GMNAccolade(id: 1, range: "1-2")
        let b = GMNAccolade(id: 1, range: "1-2")
        let c = GMNAccolade(id: 1, range: "1-2", type: "thinBrace")

        #expect(a == b)
        #expect(a != c)
    }

    @Test
    func init_defaultsOptionalsToNil() {
        let accolade = GMNAccolade(id: 3, range: "1-4")

        #expect(accolade.appearance.isEmpty)
        #expect(accolade.body.isEmpty)
        #expect(accolade.id == 3)
        #expect(accolade.ident == nil)
        #expect(accolade.range == "1-4")
        #expect(accolade.type == nil)
    }

    @Test(arguments: [("[\\accolade<1>]", 1, nil),
                      ("[\\accolade<type=\"none\">]", nil, "none"),
                      ("[\\accolade]", nil, nil)] as [(String, Int?, String?)])
    func isAcceptedWithoutIdentifierOrRange(_ input: String,
                                            _ id: Int?,
                                            _ type: String?) throws {
        guard case let .accolade(accolade) = try normalizedTag(input)
        else {
            Issue.record("Expected accolade tag")
            return
        }

        #expect(accolade.id == id)
        #expect(accolade.range == nil)
        #expect(accolade.type == type)
    }

    @Test
    func promotes() throws {
        guard case let .accolade(accolade) = try normalizedTag("[\\accolade<1,\"1-2\",\"thinBrace\">]")
        else {
            Issue.record("Expected accolade tag")
            return
        }

        #expect(accolade.id == 1)
        #expect(accolade.range == "1-2")
        #expect(accolade.type == "thinBrace")
    }

    @Test
    func promotesFromTheAlias() throws {
        guard case let .accolade(accolade) = try normalizedTag("[\\accol<2,\"1-3\">]")
        else {
            Issue.record("Expected accolade tag")
            return
        }

        #expect(accolade.id == 2)
        #expect(accolade.type == nil)
    }
}
