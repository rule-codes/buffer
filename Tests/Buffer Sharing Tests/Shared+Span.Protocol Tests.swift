#if Sharing
    import Buffer
    import Buffer_Linear
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Buffer_Sharing
    import Property
    import Span
    import Storage
    import Tagged
    import Testing

    private typealias HeapStorage<E: ~Copyable> =
        Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>

    private typealias HeapColumn<E: ~Copyable> = Buffer<HeapStorage<E>>.Linear
    private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared

    private func total<S: Span.`Protocol`>(_ s: borrowing S) -> Int where S.Element == Int {
        var sum = 0
        let span = s.span
        for i in span.indices { sum &+= span[i] }
        return sum
    }

    private struct Ticket: ~Copyable {
        let number: Int
    }

    private func numbers<S: Span.`Protocol` & ~Copyable>(_ s: borrowing S) -> [Int] where S.Element == Ticket {
        let span = s.span
        var seen: [Int] = []
        for i in span.indices { seen.append(span[i].number) }
        return seen
    }

    enum `Shared+Span.Protocol Tests` {}

    extension `Shared+Span.Protocol Tests` {
        @Suite(.serialized)
        struct `Shared Span Protocol Tests` {

            @Test
            func `the laundered span reads the boxed column, directly and via the witness`() {
                var column = HeapColumn<Int>(minimumCapacity: Tagged<Int, Cardinal>(4))
                column.append(1)
                column.append(2)
                column.append(3)
                let s = SharedColumn<Int>(column)
                let direct = s.span
                #expect(direct.count == 3)
                var sum = 0
                for i in direct.indices { sum &+= direct[i] }
                #expect(sum == 6)
                #expect(total(s) == 6)
            }

            @Test
            func `the empty column vends the lawful empty window`() {
                let s = SharedColumn<Int>(HeapColumn<Int>(minimumCapacity: Tagged<Int, Cardinal>(2)))
                let span = s.span
                #expect(span.count == 0)
                #expect(total(s) == 0)
            }

            @Test
            func `a shared buffer of elements that cannot be copied gives its span`() {
                var column = HeapColumn<Ticket>(minimumCapacity: Tagged<Ticket, Cardinal>(4))
                column.append(Ticket(number: 7))
                column.append(Ticket(number: 8))
                let shared = SharedColumn<Ticket>(column)
                #expect(numbers(shared) == [7, 8])
            }

            @Test
            func `a live span survives a sibling's gated detach-mutation unchanged`() {
                var column = HeapColumn<Int>(minimumCapacity: Tagged<Int, Cardinal>(4))
                column.append(1)
                column.append(2)
                column.append(3)
                let s = SharedColumn<Int>(column)
                var sibling = s
                let live = s.span
                sibling.append(99)
                var after = 0
                for i in live.indices { after &+= live[i] }
                #expect(after == 6)
                let siblingCount = sibling.count
                #expect(siblingCount == Tagged<Int, Cardinal>(4))
                let ourCount = s.count
                #expect(ourCount == Tagged<Int, Cardinal>(3))
            }
        }
    }
#endif
