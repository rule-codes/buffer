#if Ring
    import Buffer_Ring
    import Buffer_Test_Support
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Property
    import Storage
    import Store
    import Tagged
    import Testing

    @Suite
    struct `Buffer.Ring.Bounded+Builder Tests` {
    }

    extension `Buffer.Ring.Bounded+Builder Tests` {
        @Suite struct `Within Capacity` {}

        @Suite struct Overflow {}

        @Suite struct `Non Copyable` {}
    }

    private struct Move: ~Copyable {
        let value: Int
        init(_ value: Int) { self.value = value }
    }

    extension `Buffer.Ring.Bounded+Builder Tests`.`Within Capacity` {

        @Test
        func `Constructs within capacity`() throws {
            let ring = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(UInt(8)))
            ) {
                1
                2
                3
            }
            #expect(ring.count.underlying.rawValue == 3)
        }
    }

    extension `Buffer.Ring.Bounded+Builder Tests`.Overflow {

        @Test
        func `Throws on overflow`() {
            do throws(Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded.Error) {
                _ = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                    minimumCapacity: .init(_unchecked: Cardinal(UInt(2)))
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

    extension `Buffer.Ring.Bounded+Builder Tests`.`Non Copyable` {

        @Test
        func `Constructs noncopyable bounded ring`() throws {
            let ring = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Ring.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(UInt(4)))
            ) {
                Move(1)
                Move(2)
            }
            #expect(ring.count.underlying.rawValue == 2)
        }
    }
#endif
