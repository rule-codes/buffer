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
    import Testing

    private typealias HeapColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear
    private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared

    private func makeShared<E>(capacity: UInt) -> SharedColumn<E> {
        SharedColumn<E>(HeapColumn<E>(minimumCapacity: Tagged<E, Cardinal>(capacity)))
    }

    private enum Ledger {}

    extension Ledger {
        static let created = Atomic<Int>(0)
        static let destroyed = Atomic<Int>(0)
        static func reset() {
            created.store(0, ordering: .sequentiallyConsistent)
            destroyed.store(0, ordering: .sequentiallyConsistent)
        }
    }

    private final class Payload: Sendable {
        let value: Int
        init(_ value: Int) {
            self.value = value
            _ = Ledger.created.wrappingAdd(1, ordering: .relaxed)
        }
        deinit {
            _ = Ledger.destroyed.wrappingAdd(1, ordering: .relaxed)
        }
    }

    enum `Shared+Concurrency.Storm Tests` {}

    extension `Shared+Concurrency.Storm Tests` {
        @Suite
        struct `Shared Concurrency Storm Tests` {

            @Test(.timeLimit(.minutes(1)))
            func `readers stay on the seed while writers detach away`() async {
                var proto: SharedColumn<Int> = makeShared(capacity: 8)
                for i in 0..<4 { proto.append(i &* 10) }
                let frozen = proto
                let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
                    for _ in 0..<8 {
                        group.addTask {
                            let mine = frozen
                            var good = true
                            for _ in 0..<250 {
                                let seedIntact = mine.withSpan { span in
                                    span.count == 4 && span[0] == 0 && span[1] == 10
                                        && span[2] == 20 && span[3] == 30
                                }
                                good = good && seedIntact
                            }
                            return good
                        }
                    }
                    for t in 0..<8 {
                        group.addTask {
                            var mine = frozen
                            for k in 0..<99 {
                                mine.append(t &* 1000 &+ k)
                                if k % 3 == 0 { _ = mine.remove(from: .back) }
                            }

                            let n = mine.count
                            return n == Tagged<Int, Cardinal>(UInt(70))
                        }
                    }
                    var out: [Bool] = []
                    for await ok in group { out.append(ok) }
                    return out
                }
                #expect(outcomes.count == 16)
                #expect(outcomes.allSatisfy { $0 })
                let sourceCount = proto.count
                #expect(sourceCount == Tagged<Int, Cardinal>(4))
            }

            @Test(.timeLimit(.minutes(1)), arguments: [4, 16])
            func `interleaved read-mutate storms on independent siblings match their models`(
                width: Int
            ) async {
                var proto: SharedColumn<Int> = makeShared(capacity: 8)
                for i in 0..<4 { proto.append(i) }
                let frozen = proto
                let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
                    for t in 0..<width {
                        group.addTask {
                            var mine = frozen
                            var model = [0, 1, 2, 3]
                            var good = true
                            for k in 0..<200 {
                                switch k % 5 {
                                case 0:
                                    mine.append(t &+ k)
                                    model.append(t &+ k)

                                case 2 where model.count > 1:
                                    let got = mine.remove(from: .back)
                                    let want = model.removeLast()
                                    good = good && (got == want)

                                case 4:
                                    mine.withMutableSpan { span in
                                        if span.count > 0 { span[0] &+= 1 }
                                    }
                                    if model.count > 0 { model[0] &+= 1 }

                                default:
                                    let consistent = mine.withSpan { span in
                                        guard span.count == model.count else { return false }
                                        var same = true
                                        for i in span.indices { same = same && (span[i] == model[i]) }
                                        return same
                                    }
                                    good = good && consistent
                                }
                            }
                            let final = mine.withSpan { span in
                                guard span.count == model.count else { return false }
                                var same = true
                                for i in span.indices { same = same && (span[i] == model[i]) }
                                return same
                            }
                            return good && final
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

    extension `Shared+Concurrency.Storm Tests` {
        @Suite(.serialized)
        struct `Shared Concurrency Storm Teardown Tests` {

            @Test(.timeLimit(.minutes(1)))
            func `refcounted storm: readers, writers, and exact teardown`() async {
                Ledger.reset()
                do {
                    var proto: SharedColumn<Payload> = makeShared(capacity: 8)
                    for i in 0..<4 { proto.append(Payload(i)) }
                    let frozen = proto
                    let outcomes = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in

                        for _ in 0..<6 {
                            group.addTask {
                                let mine = frozen
                                var good = true
                                for _ in 0..<150 {
                                    let values = mine.withSpan { span in
                                        var out: [Int] = []
                                        out.reserveCapacity(span.count)
                                        for i in span.indices { out.append(span[i].value) }
                                        return out
                                    }
                                    good = good && (values == [0, 1, 2, 3])
                                }
                                return good
                            }
                        }
                        for t in 0..<6 {
                            group.addTask {
                                var mine = frozen
                                for k in 0..<20 {
                                    mine.append(Payload(t &* 100 &+ k))
                                }
                                mine.withMutableSpan { span in
                                    for i in 0..<4 { span[i] = Payload(span[i].value &+ 50) }
                                }
                                let values = mine.withSpan { span in
                                    var out: [Int] = []
                                    out.reserveCapacity(span.count)
                                    for i in span.indices { out.append(span[i].value) }
                                    return out
                                }
                                var model: [Int] = []
                                for i in 0..<4 { model.append(i &+ 50) }
                                for k in 0..<20 { model.append(t &* 100 &+ k) }
                                return values == model
                            }
                        }
                        var out: [Bool] = []
                        for await ok in group { out.append(ok) }
                        return out
                    }
                    #expect(outcomes.count == 12)
                    #expect(outcomes.allSatisfy { $0 })
                }

                let created = Ledger.created.load(ordering: .sequentiallyConsistent)
                let destroyed = Ledger.destroyed.load(ordering: .sequentiallyConsistent)
                #expect(created == 148)
                #expect(destroyed == created)
            }
        }
    }
#endif
