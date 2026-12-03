#if Shared
    import Buffer
    import Buffer_Linear
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Allocator
    import Memory_Small
    import Ordinal
    import Buffer_Shared
    import Property
    import Storage
    import Tagged
    import Testing

    private typealias HeapColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear
    private typealias SharedColumn<E: ~Copyable> = Buffer.Shared<E, HeapColumn<E>>
    private typealias BoundedColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear.Bounded
    private typealias SharedBounded<E: ~Copyable> = Buffer.Shared<E, BoundedColumn<E>>

    private func makeShared<E>(capacity: UInt) -> SharedColumn<E> {
        SharedColumn<E>(HeapColumn<E>(minimumCapacity: Tagged<E, Cardinal>(capacity)))
    }

    private func makeSharedMoveOnly<E: ~Copyable>(capacity: UInt) -> SharedColumn<E> {
        SharedColumn<E>(HeapColumn<E>(minimumCapacity: Tagged<E, Cardinal>(capacity)))
    }

    private struct Item: ~Copyable, Sendable {
        let id: Int
        init(_ id: Int) { self.id = id }
    }

    enum `Shared+Concurrency.Sendable Tests` {}

    extension `Shared+Concurrency.Sendable Tests` {
        @Suite
        struct `Shared Sendable Surface Tests` {

            @Test
            func `sendable composes across columns and rungs`() {
                let heap: SharedColumn<Int> = makeShared(capacity: 1)
                requireSendable(heap)
                let bounded = SharedBounded<Int>(BoundedColumn<Int>(minimumCapacity: Tagged<Int, Cardinal>(1)))
                requireSendable(bounded)

                let moveOnly: SharedColumn<Item> = makeSharedMoveOnly(capacity: 1)
                requireSendable(moveOnly)
                let n = moveOnly.count
                #expect(n == Tagged<Item, Cardinal>(0))
                #expect(Bool(true))
            }
        }
    }

    private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
#endif
