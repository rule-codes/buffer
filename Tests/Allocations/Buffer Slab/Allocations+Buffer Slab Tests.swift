#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit
    import Buffer
    import Buffer_Slab
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
    private typealias Slab = Buffer<Column>.Slab
    private typealias Bounded = Slab.Bounded
    private typealias Inline = Slab.Inline<4>
    private typealias Small = Slab.Small<4>

    extension Allocations {
        private static func slab() throws -> Slab {
            var made = Slab(minimumCapacity: 4)
            try made.insert(1, at: 0)
            return made
        }

        private static func bounded() throws -> Bounded {
            var made = Bounded(minimumCapacity: 4)
            try made.insert(1, at: 0)
            return made
        }

        private static func inline() throws -> Inline {
            var made = Inline()
            try made.insert(1, at: 0)
            return made
        }

        private static func small() throws -> Small {
            var made = Small()
            try made.insert(1, at: 0)
            return made
        }

        @Test
        func `Slab count by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.count", expected: 0) {
                Benchmark.consume(slab.count)
            }
        }

        @Test
        func `Slab isEmpty by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.isEmpty", expected: 0) {
                Benchmark.consume(slab.isEmpty)
            }
        }

        @Test
        func `Slab isFull by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.isFull", expected: 0) {
                Benchmark.consume(slab.isFull)
            }
        }

        @Test
        func `Slab occupancy by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.occupancy", expected: 0) {
                Benchmark.consume(slab.occupancy)
            }
        }

        @Test
        func `Slab isOccupied by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.isOccupied(at:)", expected: 0) {
                Benchmark.consume(slab.isOccupied(at: 0))
            }
        }

        @Test
        func `Slab vacancy by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.vacancy()", expected: 0) {
                Benchmark.consume(slab.vacancy())
            }
        }

        @Test
        func `Slab insert by hand`() throws {
            var slab = try Self.slab()
            Self.record("Buffer.Slab.insert(_:at:)", expected: 0) {
                do { try slab.insert(2, at: 1) } catch {}
                Benchmark.consume(slab.remove(at: 1))
            }
        }

        @Test
        func `Slab remove by hand`() throws {
            var slab = try Self.slab()
            Self.record("Buffer.Slab.remove(at:)", expected: 0) {
                do { try slab.insert(3, at: 1) } catch {}
                Benchmark.consume(slab.remove(at: 1))
            }
        }

        @Test
        func `Slab update by hand`() throws {
            var slab = try Self.slab()
            Self.record("Buffer.Slab.update(at:with:)", expected: 0) {
                do { Benchmark.consume(try slab.update(at: 0, with: 1)) } catch {}
            }
        }

        @Test
        func `Slab remove all by hand`() throws {
            var slab = try Self.slab()
            Self.record("Buffer.Slab.removeAll()", expected: 0) {
                do { try slab.insert(4, at: 1) } catch {}
                slab.removeAll()
                do { try slab.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Slab drain by hand`() throws {
            var slab = try Self.slab()
            Self.record("Buffer.Slab.drain(_:)", expected: 0) {
                slab.drain { Benchmark.consume($0) }
                do { try slab.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Bounded count by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.count", expected: 0) {
                Benchmark.consume(bounded.count)
            }
        }

        @Test
        func `Bounded isEmpty by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.isEmpty", expected: 0) {
                Benchmark.consume(bounded.isEmpty)
            }
        }

        @Test
        func `Bounded isFull by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.isFull", expected: 0) {
                Benchmark.consume(bounded.isFull)
            }
        }

        @Test
        func `Bounded occupancy by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.occupancy", expected: 0) {
                Benchmark.consume(bounded.occupancy)
            }
        }

        @Test
        func `Bounded isOccupied by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.isOccupied(at:)", expected: 0) {
                Benchmark.consume(bounded.isOccupied(at: 0))
            }
        }

        @Test
        func `Bounded vacancy by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.vacancy()", expected: 0) {
                Benchmark.consume(bounded.vacancy())
            }
        }

        @Test
        func `Bounded insert by hand`() throws {
            var bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.insert(_:at:)", expected: 0) {
                do { try bounded.insert(2, at: 1) } catch {}
                Benchmark.consume(bounded.remove(at: 1))
            }
        }

        @Test
        func `Bounded remove by hand`() throws {
            var bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.remove(at:)", expected: 0) {
                do { try bounded.insert(3, at: 1) } catch {}
                Benchmark.consume(bounded.remove(at: 1))
            }
        }

        @Test
        func `Bounded update by hand`() throws {
            var bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.update(at:with:)", expected: 0) {
                do { Benchmark.consume(try bounded.update(at: 0, with: 1)) } catch {}
            }
        }

        @Test
        func `Bounded remove all by hand`() throws {
            var bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.removeAll()", expected: 0) {
                do { try bounded.insert(4, at: 1) } catch {}
                bounded.removeAll()
                do { try bounded.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Bounded drain by hand`() throws {
            var bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.drain(_:)", expected: 0) {
                bounded.drain { Benchmark.consume($0) }
                do { try bounded.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Bounded peek by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.peek(at:)", expected: 0) {
                Benchmark.consume(bounded.peek(at: 0))
            }
        }

        @Test
        func `Inline count by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.count", expected: 0) {
                Benchmark.consume(inline.count)
            }
        }

        @Test
        func `Inline isEmpty by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.isEmpty", expected: 0) {
                Benchmark.consume(inline.isEmpty)
            }
        }

        @Test
        func `Inline isFull by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.isFull", expected: 0) {
                Benchmark.consume(inline.isFull)
            }
        }

        @Test
        func `Inline occupancy by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.occupancy", expected: 0) {
                Benchmark.consume(inline.occupancy)
            }
        }

        @Test
        func `Inline isOccupied by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.isOccupied(at:)", expected: 0) {
                Benchmark.consume(inline.isOccupied(at: 0))
            }
        }

        @Test
        func `Inline vacancy by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.vacancy()", expected: 0) {
                Benchmark.consume(inline.vacancy())
            }
        }

        @Test
        func `Inline insert by hand`() throws {
            var inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.insert(_:at:)", expected: 0) {
                do { try inline.insert(2, at: 1) } catch {}
                Benchmark.consume(inline.remove(at: 1))
            }
        }

        @Test
        func `Inline remove by hand`() throws {
            var inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.remove(at:)", expected: 0) {
                do { try inline.insert(3, at: 1) } catch {}
                Benchmark.consume(inline.remove(at: 1))
            }
        }

        @Test
        func `Inline update by hand`() throws {
            var inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.update(at:with:)", expected: 0) {
                do { Benchmark.consume(try inline.update(at: 0, with: 1)) } catch {}
            }
        }

        @Test
        func `Inline remove all by hand`() throws {
            var inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.removeAll()", expected: 0) {
                do { try inline.insert(4, at: 1) } catch {}
                inline.removeAll()
                do { try inline.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Inline drain by hand`() throws {
            var inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.drain(_:)", expected: 0) {
                inline.drain { Benchmark.consume($0) }
                do { try inline.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Inline peek by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.peek(at:)", expected: 0) {
                Benchmark.consume(inline.peek(at: 0))
            }
        }

        @Test
        func `Small count by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.count", expected: 0) {
                Benchmark.consume(small.count)
            }
        }

        @Test
        func `Small isEmpty by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.isEmpty", expected: 0) {
                Benchmark.consume(small.isEmpty)
            }
        }

        @Test
        func `Small isFull by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.isFull", expected: 0) {
                Benchmark.consume(small.isFull)
            }
        }

        @Test
        func `Small occupancy by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.occupancy", expected: 0) {
                Benchmark.consume(small.occupancy)
            }
        }

        @Test
        func `Small isOccupied by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.isOccupied(at:)", expected: 0) {
                Benchmark.consume(small.isOccupied(at: 0))
            }
        }

        @Test
        func `Small vacancy by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.vacancy()", expected: 0) {
                Benchmark.consume(small.vacancy())
            }
        }

        @Test
        func `Small insert by hand`() throws {
            var small = try Self.small()
            Self.record("Buffer.Slab.Small.insert(_:at:)", expected: 0) {
                do { try small.insert(2, at: 1) } catch {}
                Benchmark.consume(small.remove(at: 1))
            }
        }

        @Test
        func `Small remove by hand`() throws {
            var small = try Self.small()
            Self.record("Buffer.Slab.Small.remove(at:)", expected: 0) {
                do { try small.insert(3, at: 1) } catch {}
                Benchmark.consume(small.remove(at: 1))
            }
        }

        @Test
        func `Small update by hand`() throws {
            var small = try Self.small()
            Self.record("Buffer.Slab.Small.update(at:with:)", expected: 0) {
                do { Benchmark.consume(try small.update(at: 0, with: 1)) } catch {}
            }
        }

        @Test
        func `Small remove all by hand`() throws {
            var small = try Self.small()
            Self.record("Buffer.Slab.Small.removeAll()", expected: 0) {
                do { try small.insert(4, at: 1) } catch {}
                small.removeAll()
                do { try small.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Small drain by hand`() throws {
            var small = try Self.small()
            Self.record("Buffer.Slab.Small.drain(_:)", expected: 0) {
                small.drain { Benchmark.consume($0) }
                do { try small.insert(1, at: 0) } catch {}
            }
        }

        @Test
        func `Small peek by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.peek(at:)", expected: 0) {
                Benchmark.consume(small.peek(at: 0))
            }
        }

        @Test
        func `Slab init by hand`() {
            Self.record("Buffer.Slab.init(minimumCapacity: Tagged<E, Cardinal>)", expected: 2) {
                Benchmark.consume(Slab(minimumCapacity: 4).count)
            }
        }

        @Test
        func `Slab init by hand with a checked capacity`() {
            Self.record("Buffer.Slab.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 2) {
                Benchmark.consume(Slab(minimumCapacity: .init(clamping: 4)).count)
            }
        }

        @Test
        func `Slab capacity by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.capacity", expected: 0) {
                Benchmark.consume(slab.capacity)
            }
        }

        @Test
        func `Slab peek by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.peek(at:)", expected: 0) {
                Benchmark.consume(slab.peek(at: 0))
            }
        }

        @Test
        func `Slab with element by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.withElement(at:_:)", expected: 0) {
                do { Benchmark.consume(try slab.withElement(at: 0) { $0 }) } catch {}
            }
        }

        @Test
        func `Slab occupied by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.occupied", expected: 0) {
                Benchmark.consume(slab.occupied)
            }
        }

        @Test
        func `Slab for each by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.forEach", expected: 0) {
                slab.forEach.occupied { Benchmark.consume($0) }
            }
        }

        @Test
        func `Slab clone by hand`() throws {
            let slab = try Self.slab()
            Self.record("Buffer.Slab.clone()", expected: 1) {
                Benchmark.consume(slab.clone().count)
            }
        }

        @Test
        func `Bounded init by hand`() {
            Self.record("Buffer.Slab.Bounded.init(minimumCapacity: Tagged<E, Cardinal>)", expected: 2) {
                Benchmark.consume(Bounded(minimumCapacity: 4).count)
            }
        }

        @Test
        func `Bounded init by hand with a checked capacity`() {
            Self.record("Buffer.Slab.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 2) {
                Benchmark.consume(Bounded(minimumCapacity: .init(clamping: 4)).count)
            }
        }

        @Test
        func `Bounded init elements by hand`() {
            Self.record("Buffer.Slab.Bounded.init(_:capacity:)", expected: 2) {
                do {
                    let made = try Bounded([1, 2], capacity: 4)
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Bounded clone by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.clone()", expected: 1) {
                Benchmark.consume(bounded.clone().count)
            }
        }

        @Test
        func `Bounded for each by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.forEach", expected: 0) {
                bounded.forEach.occupied { Benchmark.consume($0) }
            }
        }

        @Test
        func `Inline init by hand`() {
            Self.record("Buffer.Slab.Inline.init()", expected: 0) {
                Benchmark.consume(Inline().count)
            }
        }

        @Test
        func `Inline init elements by hand`() {
            Self.record("Buffer.Slab.Inline.init(_:)", expected: 0) {
                do {
                    let made = try Inline([1, 2])
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Inline make iterator by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.makeIterator()", expected: 1) {
                var iterator: [Int].Iterator = inline.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Inline iterable iterator by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.iterableMakeIterator()", expected: 2) {
                var iterator = inline.iterableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Small init by hand`() {
            Self.record("Buffer.Slab.Small.init()", expected: 0) {
                Benchmark.consume(Small().count)
            }
        }

        @Test
        func `Small isSpilled by hand`() throws {
            let small = try Self.small()
            Self.record("Buffer.Slab.Small.isSpilled", expected: 0) {
                Benchmark.consume(small.isSpilled)
            }
        }

        @Test
        func `Slab borrow occupied by hand`() throws {
            let slab = try Self.slab()
            Self.record(
                "Property.Borrow.occupied(_: (Index::Index<Bit::Bit>) -> Void) where Base == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Slab, Tag == Sequence.ForEach",
                expected: 0
            ) {
                slab.forEach.occupied { Benchmark.consume($0) }
            }
        }

        @Test
        func `Bounded borrow occupied by hand`() throws {
            let bounded = try Self.bounded()
            Self.record(
                "Property.Borrow.occupied(_: (Index::Index<Bit::Bit>) -> Void) where Base == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Slab.Bounded, Tag == Sequence.ForEach",
                expected: 0
            ) {
                bounded.forEach.occupied { Benchmark.consume($0) }
            }
        }

        @Test
        func `Slab Bounded occupied by hand`() throws {
            let bounded = try Self.bounded()
            Self.record("Buffer.Slab.Bounded.occupied(from:)", expected: 0) { Benchmark.consume(bounded.occupied(from: 1)) }
        }

        @Test
        func `Slab Inline occupied by hand`() throws {
            let inline = try Self.inline()
            Self.record("Buffer.Slab.Inline.occupied(from:)", expected: 0) { Benchmark.consume(inline.occupied(from: 1)) }
        }
    }
#endif
