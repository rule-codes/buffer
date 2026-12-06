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
        struct `Output Span` {
            @Suite struct Unit {}
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Output Span` {
        @Suite struct `Edge Case` {}

        @Suite struct `Non Copyable` {}

        @Suite struct Throwing {}
    }

    private struct MoveOnly: ~Copyable {
        let value: Int
        init(_ value: Int) { self.value = value }
    }

    private enum FixtureError: Swift::Error, Equatable {
        case deliberate
    }

    extension `Buffer.Linear.Bounded Tests`.`Output Span`.Unit {

        @Test
        func `init fills the OutputSpan exactly`() throws {

            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(4))
            ) { span in
                span.append(10)
                span.append(20)
                span.append(30)
                span.append(40)
            }
            #expect(buffer.count == .init(_unchecked: Cardinal(4)))
            #expect(buffer.capacity == .init(_unchecked: Cardinal(4)))
        }

        @Test
        func `init with partial population leaves correct count`() throws {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(8))
            ) { span in
                span.append(1)
                span.append(2)
                span.append(3)
            }
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
            #expect(buffer.capacity == .init(_unchecked: Cardinal(8)))
            #expect(buffer.isFull == false)
        }

        @Test
        func `init with empty closure yields empty buffer`() throws {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(4))
            ) { _ in }
            #expect(buffer.isEmpty == true)
            #expect(buffer.count == .zero)
            #expect(buffer.capacity == .init(_unchecked: Cardinal(4)))
        }

        @Test
        func `init with zero capacity`() throws {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .zero
            ) { _ in }
            #expect(buffer.isEmpty == true)
            #expect(buffer.count == .zero)
        }

        @Test
        func `capacity is pinned to the exact requested capacity`() throws {
            let four = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(4))
            ) { _ in }
            #expect(four.capacity == .init(_unchecked: Cardinal(4)))

            let nine = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(9))
            ) { _ in }
            #expect(nine.capacity == .init(_unchecked: Cardinal(9)))
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Output Span`.`Edge Case` {

        @Test
        func `OutputSpan freeCapacity decreases with appends`() throws {
            var captured: [Int] = []
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(3))
            ) { span in
                captured.append(span.freeCapacity)
                span.append(100)
                captured.append(span.freeCapacity)
                span.append(200)
                captured.append(span.freeCapacity)
            }
            #expect(captured == [3, 2, 1])
            #expect(buffer.count == .init(_unchecked: Cardinal(2)))
        }

        @Test
        func `OutputSpan isFull reflects requested capacity`() throws {
            var fullAtEnd: Bool = false
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                capacity: .init(_unchecked: Cardinal(2))
            ) { span in
                span.append(1)
                span.append(2)
                fullAtEnd = span.isFull
            }
            #expect(fullAtEnd == true)
            #expect(buffer.count == .init(_unchecked: Cardinal(2)))
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Output Span`.`Non Copyable` {

        @Test
        func `init with noncopyable elements`() throws {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<MoveOnly>>.Linear
                .Bounded(capacity: .init(_unchecked: Cardinal(3))) { span in
                    span.append(MoveOnly(1))
                    span.append(MoveOnly(2))
                    span.append(MoveOnly(3))
                }
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
        }

        @Test
        func `init partial-populate with noncopyable elements`() throws {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<MoveOnly>>.Linear
                .Bounded(capacity: .init(_unchecked: Cardinal(5))) { span in
                    span.append(MoveOnly(42))
                }
            #expect(buffer.count == .one)
            #expect(buffer.capacity == .init(_unchecked: Cardinal(5)))
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Output Span`.Throwing {

        @Test
        func `init throws propagates the error`() {
            #expect(throws: FixtureError.deliberate) {
                _ = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                    capacity: .init(_unchecked: Cardinal(4))
                ) { span throws(FixtureError) in
                    span.append(1)
                    span.append(2)
                    throw FixtureError.deliberate
                }
            }
        }

        @Test
        func `init throws with noncopyable elements — elements cleaned up`() {

            #expect(throws: FixtureError.deliberate) {
                _ = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<MoveOnly>>.Linear
                    .Bounded(capacity: .init(_unchecked: Cardinal(3))) { span throws(FixtureError) in
                        span.append(MoveOnly(1))
                        span.append(MoveOnly(2))
                        throw FixtureError.deliberate
                    }
            }
        }
    }
#endif
