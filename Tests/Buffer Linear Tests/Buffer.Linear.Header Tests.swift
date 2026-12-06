#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    extension `Buffer.Linear Tests` {
        @Suite
        struct `Header State` {
            @Suite struct Unit {}
        }
    }

    extension `Buffer.Linear Tests`.`Header State` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Linear Tests`.`Header State`.Unit {

        @Test
        func `init sets count to zero`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(8))
            let header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: .init(_unchecked: Cardinal(8))
            )
            #expect(header.count == .zero)
            #expect(header.capacity == cap)
        }

        @Test
        func `isEmpty and isFull`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(4))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            #expect(header.isEmpty)
            #expect(!header.isFull)

            header.count = cap
            #expect(!header.isEmpty)
            #expect(header.isFull)
        }

        @Test
        func `initialization is always .empty or .one`() {
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: .init(_unchecked: Cardinal(8))
            )

            switch header.initialization {
            case .empty:
                break

            default:
                Issue.record("Expected .empty")
            }

            header.count = .init(_unchecked: Cardinal(5))
            switch header.initialization {
            case .one(let range):
                #expect(range.lowerBound == .init(_unchecked: Ordinal(0)))
                #expect(range.upperBound == .init(_unchecked: Ordinal(5)))

            default:
                Issue.record("Expected .one(0..<5)")
            }
        }
    }

    extension `Buffer.Linear Tests`.`Header State`.`Edge Case` {

        @Test
        func `initialization linearize — always starts from zero`() {
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: .init(_unchecked: Cardinal(8))
            )
            header.count = .init(_unchecked: Cardinal(3))

            switch header.initialization {
            case .one(let range):
                #expect(range.lowerBound == .init(_unchecked: Ordinal(0)))
                #expect(range.upperBound == .init(_unchecked: Ordinal(3)))

            default:
                Issue.record("Expected .one")
            }
        }

        @Test
        func `full header initialization covers entire capacity`() {
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: .init(_unchecked: Cardinal(4))
            )
            header.count = .init(_unchecked: Cardinal(4))
            switch header.initialization {
            case .one(let range):
                #expect(range.lowerBound == .init(_unchecked: Ordinal(0)))
                #expect(range.upperBound == .init(_unchecked: Ordinal(4)))

            default:
                Issue.record("Expected .one(0..<4)")
            }
        }
    }
#endif
