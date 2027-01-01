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
    import Synchronization
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    private typealias HeapColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear
    private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared

    private func makeShared<E>(capacity: UInt) -> SharedColumn<E> {
        SharedColumn<E>(HeapColumn<E>(minimumCapacity: .init(clamping: Tagged<E, Cardinal>(capacity))))
    }

    private func makeSharedMoveOnly(capacity: UInt) -> SharedColumn<Item> {
        SharedColumn<Item>(HeapColumn<Item>(minimumCapacity: .init(clamping: Tagged<Item, Cardinal>(capacity))))
    }

    private final class Ledger: Sendable {
        let created = Atomic<Int>(0)
        let destroyed = Atomic<Int>(0)
    }

    private struct Item: ~Copyable {
        let id: Int
        let ledger: Ledger
        init(_ id: Int, _ ledger: Ledger) {
            self.id = id
            self.ledger = ledger
            _ = ledger.created.wrappingAdd(1, ordering: .relaxed)
        }
        deinit {
            _ = ledger.destroyed.wrappingAdd(1, ordering: .relaxed)
        }
    }

    enum `Shared+Concurrency.Span Tests` {}

    extension `Shared+Concurrency.Span Tests` {
        @Suite
        struct `Shared Concurrency Span Window Tests` {

            @Test(.hang, arguments: [4, 12])
            func `span borrows end before detach; the window holds under concurrency`(width: Int) async {
                var proto: SharedColumn<Int> = makeShared(capacity: 8)
                proto.append(1)
                proto.append(2)
                proto.append(3)
                let frozen = proto
                let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
                    for t in 0..<width {
                        group.addTask {
                            var mine = frozen
                            let before = mine.withSpan { span in
                                var acc = 0
                                for i in span.indices { acc &+= span[i] }
                                return acc
                            }
                            let sharedBefore = (mine._boxID == frozen._boxID)
                            mine.modify { column in
                                column.append(40 &+ t)
                            }
                            let diverged = (mine._boxID != frozen._boxID)
                            let after = mine.withSpan { span in
                                var acc = 0
                                for i in span.indices { acc &+= span[i] }
                                return acc
                            }
                            return before == 6 && sharedBefore && diverged && after == 46 &+ t
                        }
                    }
                    var out: [Bool] = []
                    for await ok in group { out.append(ok) }
                    return out
                }
                #expect(outcomes.count == width)
                #expect(outcomes.allSatisfy { $0 })
            }

            @Test(.hang)
            func `borrow-only traffic never trips the gate`() async {
                var proto: SharedColumn<Int> = makeShared(capacity: 4)
                proto.append(7)
                proto.append(8)
                let frozen = proto
                let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
                    for _ in 0..<12 {
                        group.addTask {
                            let mine = frozen
                            var good = true
                            for _ in 0..<200 {
                                let stillShared = (mine._boxID == frozen._boxID)
                                let viaColumn = mine.read { column in
                                    column.count == Tagged<Int, Cardinal>(2)
                                }
                                let viaSpan = mine.withSpan { span in
                                    span.count == 2 && span[0] == 7 && span[1] == 8
                                }
                                good = good && stillShared && viaColumn && viaSpan
                            }
                            return good
                        }
                    }
                    var out: [Bool] = []
                    for await ok in group { out.append(ok) }
                    return out
                }
                #expect(outcomes.count == 12)
                #expect(outcomes.allSatisfy { $0 })
                let sourceUntouched = (proto._boxID == frozen._boxID)
                #expect(sourceUntouched)
            }

            @Test(.hang, arguments: [4, 12])
            func `the payload-threading withUnique form moves values in lawfully`(width: Int) async {
                var proto: SharedColumn<Int> = makeShared(capacity: 8)
                proto.append(5)
                let frozen = proto
                let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
                    for t in 0..<width {
                        group.addTask {
                            var mine = frozen
                            mine.modify(consuming: 90 &+ t) { column, value in
                                column.append(value)
                            }
                            return mine.withSpan { span in
                                span.count == 2 && span[0] == 5 && span[1] == 90 &+ t
                            }
                        }
                    }
                    var out: [Bool] = []
                    for await ok in group { out.append(ok) }
                    return out
                }
                #expect(outcomes.count == width)
                #expect(outcomes.allSatisfy { $0 })
            }
        }
    }

    extension `Shared+Concurrency.Span Tests` {
        @Suite
        struct `Shared Concurrency Move Only Tests` {

            @Test(.hang)
            func `concurrent task-local move-only columns: no-op gates and exact teardown`() async {
                let ledger = Ledger()
                let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
                    for t in 0..<12 {
                        group.addTask {
                            var column: SharedColumn<Item> = makeSharedMoveOnly(capacity: 8)
                            column.append(Item(t &* 10, ledger))
                            column.append(Item(t &* 10 &+ 1, ledger))
                            column.modify { buffer in
                                buffer.append(Item(t &* 10 &+ 2, ledger))
                            }
                            guard let took = column.remove(from: .back) else { return false }
                            let tookID = took.id
                            _ = consume took
                            let n = column.count
                            return tookID == t &* 10 &+ 2 && n == Tagged<Item, Cardinal>(2)
                        }
                    }
                    var out: [Bool] = []
                    for await ok in group { out.append(ok) }
                    return out
                }
                #expect(outcomes.count == 12)
                #expect(outcomes.allSatisfy { $0 })

                let created = ledger.created.load(ordering: .sequentiallyConsistent)
                let destroyed = ledger.destroyed.load(ordering: .sequentiallyConsistent)
                #expect(created == 36)
                #expect(destroyed == created)
            }
        }
    }

    extension `Shared+Concurrency.Span Tests` {
        @Suite
        struct `Shared Span Allocator Tests` {

            @Test
            func `span access works on a heap-backed column`() {
                typealias Column = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear
                var shared = Buffer<Column>.Shared(Column(minimumCapacity: .init(clamping: 4)))
                shared.append(5)
                shared.append(6)
                shared.withMutableSpan { span in span[0] = 50 }
                let sum = shared.withSpan { span in span[0] &+ span[1] }
                #expect(sum == 56)
            }
        }
    }
#endif
