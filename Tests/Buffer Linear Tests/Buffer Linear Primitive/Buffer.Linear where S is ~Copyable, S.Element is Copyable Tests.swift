#if Linear
    import Buffer
    import Buffer_Linear
    import Memory
    import Memory_Small
    import Storage
    import Testing

    private typealias Linear = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear

    private struct Claiming: Swift::Sequence {
        let elements: [Int]
        let underestimatedCount: Int

        func makeIterator() -> [Int].Iterator { elements.makeIterator() }
    }

    private func contents(of buffer: borrowing Linear) -> [Int] {
        var found: [Int] = []
        buffer.forEach { found.append($0) }
        return found
    }

    @Suite struct `Buffer.Linear where S is ~Copyable, S.Element is Copyable Tests` {

        @Test(arguments: [0, 1, 2, 7, 64], [0, 1, 3, 64, 100])
        func `appending a sequence adds each element in order, whatever count it claims`(size: Int, claimed: Int) {
            let added = Array(100..<100 + size)
            var buffer = Linear(minimumCapacity: .init(clamping: 2))
            buffer.append(1)
            buffer.append(contentsOf: Claiming(elements: added, underestimatedCount: min(claimed, size)))
            buffer.append(contentsOf: added)
            #expect(contents(of: buffer) == [1] + added + added)
        }
    }
#endif
