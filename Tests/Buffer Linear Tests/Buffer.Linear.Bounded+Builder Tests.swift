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

    extension `Buffer.Linear.Bounded Tests` {
        @Suite
        struct `Result Builder` {
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Result Builder` {
        @Suite struct `Within Capacity` {}

        @Suite struct Overflow {}

        @Suite struct `Non Copyable` {}
    }

    private struct Move: ~Copyable {
        let value: Int
        init(_ value: Int) { self.value = value }
    }

    extension `Buffer.Linear.Bounded Tests`.`Result Builder`.`Within Capacity` {

        @Test
        func `Constructs within capacity`() throws {
            let buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                .Bounded(minimumCapacity: .init(_unchecked: Cardinal(8))) {
                    1
                    2
                    3
                }
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Result Builder`.Overflow {

        @Test
        func `Throws on overflow`() {
            do {
                _ = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                    minimumCapacity: .init(_unchecked: Cardinal(2))
                ) {
                    1
                    2
                    3
                }
                Issue.record("expected throw")
            } catch let error {
                #expect(error == .capacityExceeded)
            }
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Result Builder`.`Non Copyable` {

        @Test
        func `Constructs noncopyable bounded buffer`() throws {
            let buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear
                .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4))) {
                    Move(1)
                    Move(2)
                }
            #expect(buffer.count == .init(_unchecked: Cardinal(2)))
        }
    }
#endif
