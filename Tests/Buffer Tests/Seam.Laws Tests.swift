import Buffer
import Buffer_Test_Support
import Index
import Testing

private struct Gapped: Buffer.`Protocol` {
    typealias Element = Int

    let count: Index<Int>.Count

    func occupied(from slot: Index<Int>) -> Index<Int> {
        slot < 3 ? 3 : slot
    }
}

private struct Dense: Buffer.`Protocol` {
    typealias Element = Int

    let count: Index<Int>.Count
}

@Suite struct `Seam.Laws Tests` {
    @Test(arguments: [UInt(0), 1, 4])
    func `the occupied slot is never before the one asked for`(count: UInt) {
        let slots: [Index<Int>] = [0, 1, 3, 7]
        for slot in slots {
            #expect(Seam.Laws.occupancy(Dense(count: Index<Int>.Count(count)), from: slot))
            #expect(Seam.Laws.occupancy(Gapped(count: Index<Int>.Count(count)), from: slot))
        }
    }
}
