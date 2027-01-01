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
    import Storage
    import Tagged
    import Testing

    private typealias HeapColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear
    private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared
    private typealias BoundedColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear.Bounded
    private typealias SharedBounded<E: ~Copyable> = Buffer<BoundedColumn<E>>.Shared

    private func makeShared<E>(capacity: UInt) -> SharedColumn<E> {
        SharedColumn<E>(HeapColumn<E>(minimumCapacity: .init(clamping: Tagged<E, Cardinal>(capacity))))
    }

    private func makeSharedMoveOnly(capacity: UInt) -> SharedColumn<Item> {
        SharedColumn<Item>(HeapColumn<Item>(minimumCapacity: .init(clamping: Tagged<Item, Cardinal>(capacity))))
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
                let bounded = SharedBounded<Int>(BoundedColumn<Int>(minimumCapacity: .init(clamping: 1)))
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
