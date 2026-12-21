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
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var slab: Slab = {
            var made = Slab(minimumCapacity: 4)
            made.insert(1, at: 0)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var bounded: Bounded = {
            var made = Bounded(minimumCapacity: 4)
            made.insert(1, at: 0)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var inline: Inline = {
            var made = Inline()
            made.insert(1, at: 0)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var small: Small = {
            var made = Small()
            made.insert(1, at: 0)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var header = Slab.Header(capacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var storage = Column.create(minimumCapacity: 4)
        private static let fixed = Slab.Header.Static<1>()

        @Test
        func `Slab count by hand`() {
            Self.record("Buffer.Slab.count", expected: 0) {
                Benchmark.consume(Self.slab.count)
            }
        }

        @Test
        func `Slab isEmpty by hand`() {
            Self.record("Buffer.Slab.isEmpty", expected: 0) {
                Benchmark.consume(Self.slab.isEmpty)
            }
        }

        @Test
        func `Slab isFull by hand`() {
            Self.record("Buffer.Slab.isFull", expected: 0) {
                Benchmark.consume(Self.slab.isFull)
            }
        }

        @Test
        func `Slab occupancy by hand`() {
            Self.record("Buffer.Slab.occupancy", expected: 0) {
                Benchmark.consume(Self.slab.occupancy)
            }
        }

        @Test
        func `Slab isOccupied by hand`() {
            Self.record("Buffer.Slab.isOccupied(at:)", expected: 0) {
                Benchmark.consume(Self.slab.isOccupied(at: 0))
            }
        }

        @Test
        func `Slab vacancy by hand`() {
            Self.record("Buffer.Slab.vacancy()", expected: 0) {
                Benchmark.consume(Self.slab.vacancy())
            }
        }

        @Test
        func `Slab insert by hand`() {
            Self.record("Buffer.Slab.insert(_:at:)", expected: 0) {
                Self.slab.insert(2, at: 1)
                Benchmark.consume(Self.slab.remove(at: 1))
            }
        }

        @Test
        func `Slab remove by hand`() {
            Self.record("Buffer.Slab.remove(at:)", expected: 0) {
                Self.slab.insert(3, at: 1)
                Benchmark.consume(Self.slab.remove(at: 1))
            }
        }

        @Test
        func `Slab update by hand`() {
            Self.record("Buffer.Slab.update(at:with:)", expected: 0) {
                Benchmark.consume(Self.slab.update(at: 0, with: 1))
            }
        }

        @Test
        func `Slab remove all by hand`() {
            Self.record("Buffer.Slab.removeAll()", expected: 5) {
                Self.slab.insert(4, at: 1)
                Self.slab.removeAll()
                Self.slab.insert(1, at: 0)
            }
        }

        @Test
        func `Slab drain by hand`() {
            Self.record("Buffer.Slab.drain(_:)", expected: 3) {
                Self.slab.drain { Benchmark.consume($0) }
                Self.slab.insert(1, at: 0)
            }
        }

        @Test
        func `Slab drain property by hand`() {
            Self.record("Buffer.Slab.drain", expected: 3) {
                Self.slab.drain.callAsFunction { Benchmark.consume($0) }
                Self.slab.insert(1, at: 0)
            }
        }

        @Test
        func `Bounded count by hand`() {
            Self.record("Buffer.Slab.Bounded.count", expected: 0) {
                Benchmark.consume(Self.bounded.count)
            }
        }

        @Test
        func `Bounded isEmpty by hand`() {
            Self.record("Buffer.Slab.Bounded.isEmpty", expected: 0) {
                Benchmark.consume(Self.bounded.isEmpty)
            }
        }

        @Test
        func `Bounded isFull by hand`() {
            Self.record("Buffer.Slab.Bounded.isFull", expected: 0) {
                Benchmark.consume(Self.bounded.isFull)
            }
        }

        @Test
        func `Bounded occupancy by hand`() {
            Self.record("Buffer.Slab.Bounded.occupancy", expected: 0) {
                Benchmark.consume(Self.bounded.occupancy)
            }
        }

        @Test
        func `Bounded isOccupied by hand`() {
            Self.record("Buffer.Slab.Bounded.isOccupied(at:)", expected: 0) {
                Benchmark.consume(Self.bounded.isOccupied(at: 0))
            }
        }

        @Test
        func `Bounded vacancy by hand`() {
            Self.record("Buffer.Slab.Bounded.vacancy()", expected: 0) {
                Benchmark.consume(Self.bounded.vacancy())
            }
        }

        @Test
        func `Bounded insert by hand`() {
            Self.record("Buffer.Slab.Bounded.insert(_:at:)", expected: 0) {
                Self.bounded.insert(2, at: 1)
                Benchmark.consume(Self.bounded.remove(at: 1))
            }
        }

        @Test
        func `Bounded remove by hand`() {
            Self.record("Buffer.Slab.Bounded.remove(at:)", expected: 0) {
                Self.bounded.insert(3, at: 1)
                Benchmark.consume(Self.bounded.remove(at: 1))
            }
        }

        @Test
        func `Bounded update by hand`() {
            Self.record("Buffer.Slab.Bounded.update(at:with:)", expected: 0) {
                Benchmark.consume(Self.bounded.update(at: 0, with: 1))
            }
        }

        @Test
        func `Bounded remove all by hand`() {
            Self.record("Buffer.Slab.Bounded.removeAll()", expected: 5) {
                Self.bounded.insert(4, at: 1)
                Self.bounded.removeAll()
                Self.bounded.insert(1, at: 0)
            }
        }

        @Test
        func `Bounded drain by hand`() {
            Self.record("Buffer.Slab.Bounded.drain(_:)", expected: 3) {
                Self.bounded.drain { Benchmark.consume($0) }
                Self.bounded.insert(1, at: 0)
            }
        }

        @Test
        func `Bounded drain property by hand`() {
            Self.record("Buffer.Slab.Bounded.drain", expected: 3) {
                Self.bounded.drain.callAsFunction { Benchmark.consume($0) }
                Self.bounded.insert(1, at: 0)
            }
        }

        @Test
        func `Bounded peek by hand`() {
            Self.record("Buffer.Slab.Bounded.peek(at:)", expected: 0) {
                Benchmark.consume(Self.bounded.peek(at: 0))
            }
        }

        @Test
        func `Inline count by hand`() {
            Self.record("Buffer.Slab.Inline.count", expected: 0) {
                Benchmark.consume(Self.inline.count)
            }
        }

        @Test
        func `Inline isEmpty by hand`() {
            Self.record("Buffer.Slab.Inline.isEmpty", expected: 0) {
                Benchmark.consume(Self.inline.isEmpty)
            }
        }

        @Test
        func `Inline isFull by hand`() {
            Self.record("Buffer.Slab.Inline.isFull", expected: 0) {
                Benchmark.consume(Self.inline.isFull)
            }
        }

        @Test
        func `Inline occupancy by hand`() {
            Self.record("Buffer.Slab.Inline.occupancy", expected: 0) {
                Benchmark.consume(Self.inline.occupancy)
            }
        }

        @Test
        func `Inline isOccupied by hand`() {
            Self.record("Buffer.Slab.Inline.isOccupied(at:)", expected: 0) {
                Benchmark.consume(Self.inline.isOccupied(at: 0))
            }
        }

        @Test
        func `Inline vacancy by hand`() {
            Self.record("Buffer.Slab.Inline.vacancy()", expected: 0) {
                Benchmark.consume(Self.inline.vacancy())
            }
        }

        @Test
        func `Inline insert by hand`() {
            Self.record("Buffer.Slab.Inline.insert(_:at:)", expected: 0) {
                Self.inline.insert(2, at: 1)
                Benchmark.consume(Self.inline.remove(at: 1))
            }
        }

        @Test
        func `Inline remove by hand`() {
            Self.record("Buffer.Slab.Inline.remove(at:)", expected: 0) {
                Self.inline.insert(3, at: 1)
                Benchmark.consume(Self.inline.remove(at: 1))
            }
        }

        @Test
        func `Inline update by hand`() {
            Self.record("Buffer.Slab.Inline.update(at:with:)", expected: 0) {
                Benchmark.consume(Self.inline.update(at: 0, with: 1))
            }
        }

        @Test
        func `Inline remove all by hand`() {
            Self.record("Buffer.Slab.Inline.removeAll()", expected: 0) {
                Self.inline.insert(4, at: 1)
                Self.inline.removeAll()
                Self.inline.insert(1, at: 0)
            }
        }

        @Test
        func `Inline drain by hand`() {
            Self.record("Buffer.Slab.Inline.drain(_:)", expected: 0) {
                Self.inline.drain { Benchmark.consume($0) }
                Self.inline.insert(1, at: 0)
            }
        }

        @Test
        func `Inline drain property by hand`() {
            Self.record("Buffer.Slab.Inline.drain", expected: 0) {
                Self.inline.drain.callAsFunction { Benchmark.consume($0) }
                Self.inline.insert(1, at: 0)
            }
        }

        @Test
        func `Inline peek by hand`() {
            Self.record("Buffer.Slab.Inline.peek(at:)", expected: 0) {
                Benchmark.consume(Self.inline.peek(at: 0))
            }
        }

        @Test
        func `Small count by hand`() {
            Self.record("Buffer.Slab.Small.count", expected: 0) {
                Benchmark.consume(Self.small.count)
            }
        }

        @Test
        func `Small isEmpty by hand`() {
            Self.record("Buffer.Slab.Small.isEmpty", expected: 0) {
                Benchmark.consume(Self.small.isEmpty)
            }
        }

        @Test
        func `Small isFull by hand`() {
            Self.record("Buffer.Slab.Small.isFull", expected: 0) {
                Benchmark.consume(Self.small.isFull)
            }
        }

        @Test
        func `Small occupancy by hand`() {
            Self.record("Buffer.Slab.Small.occupancy", expected: 0) {
                Benchmark.consume(Self.small.occupancy)
            }
        }

        @Test
        func `Small isOccupied by hand`() {
            Self.record("Buffer.Slab.Small.isOccupied(at:)", expected: 0) {
                Benchmark.consume(Self.small.isOccupied(at: 0))
            }
        }

        @Test
        func `Small vacancy by hand`() {
            Self.record("Buffer.Slab.Small.vacancy()", expected: 0) {
                Benchmark.consume(Self.small.vacancy())
            }
        }

        @Test
        func `Small insert by hand`() {
            Self.record("Buffer.Slab.Small.insert(_:at:)", expected: 0) {
                Self.small.insert(2, at: 1)
                Benchmark.consume(Self.small.remove(at: 1))
            }
        }

        @Test
        func `Small remove by hand`() {
            Self.record("Buffer.Slab.Small.remove(at:)", expected: 0) {
                Self.small.insert(3, at: 1)
                Benchmark.consume(Self.small.remove(at: 1))
            }
        }

        @Test
        func `Small update by hand`() {
            Self.record("Buffer.Slab.Small.update(at:with:)", expected: 0) {
                Benchmark.consume(Self.small.update(at: 0, with: 1))
            }
        }

        @Test
        func `Small remove all by hand`() {
            Self.record("Buffer.Slab.Small.removeAll()", expected: 0) {
                Self.small.insert(4, at: 1)
                Self.small.removeAll()
                Self.small.insert(1, at: 0)
            }
        }

        @Test
        func `Small drain by hand`() {
            Self.record("Buffer.Slab.Small.drain(_:)", expected: 0) {
                Self.small.drain { Benchmark.consume($0) }
                Self.small.insert(1, at: 0)
            }
        }

        @Test
        func `Small drain property by hand`() {
            Self.record("Buffer.Slab.Small.drain", expected: 0) {
                Self.small.drain.callAsFunction { Benchmark.consume($0) }
                Self.small.insert(1, at: 0)
            }
        }

        @Test
        func `Small peek by hand`() {
            Self.record("Buffer.Slab.Small.peek(at:)", expected: 0) {
                Benchmark.consume(Self.small.peek(at: 0))
            }
        }

        @Test
        func `Slab init by hand`() {
            Self.record("Buffer.Slab.init(minimumCapacity:)", expected: 2) {
                Benchmark.consume(Slab(minimumCapacity: 4).count)
            }
        }

        @Test
        func `Slab capacity by hand`() {
            Self.record("Buffer.Slab.capacity", expected: 0) {
                Benchmark.consume(Self.slab.capacity)
            }
        }

        @Test
        func `Slab subscript by hand`() {
            Self.record("Buffer.Slab.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.slab[0])
            }
        }

        @Test
        func `Slab occupied by hand`() {
            Self.record("Buffer.Slab.occupied", expected: 0) {
                Benchmark.consume(Self.slab.occupied)
            }
        }

        @Test
        func `Slab for each by hand`() {
            Self.record("Buffer.Slab.forEach", expected: 2) {
                Self.slab.forEach.occupied { Benchmark.consume($0) }
            }
        }

        @Test
        func `Slab for each occupied by hand`() {
            Self.record("Property.Borrow.occupied(_:)", expected: 4) {
                Self.slab.forEach.occupied { Benchmark.consume($0) }
                Self.bounded.forEach.occupied { Benchmark.consume($0) }
            }
        }

        @Test
        func `Slab clone by hand`() {
            Self.record("Buffer.Slab.clone()", expected: 5) {
                Benchmark.consume(Self.slab.clone().count)
            }
        }

        @Test
        func `Bounded init by hand`() {
            Self.record("Buffer.Slab.Bounded.init(minimumCapacity:)", expected: 2) {
                Benchmark.consume(Bounded(minimumCapacity: 4).count)
            }
        }

        @Test
        func `Bounded init elements by hand`() {
            Self.record("Buffer.Slab.Bounded.init(_:capacity:)", expected: 6) {
                do {
                    let made = try Bounded([1, 2], capacity: 4)
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Bounded clone by hand`() {
            Self.record("Buffer.Slab.Bounded.clone()", expected: 5) {
                Benchmark.consume(Self.bounded.clone().count)
            }
        }

        @Test
        func `Bounded for each by hand`() {
            Self.record("Buffer.Slab.Bounded.forEach", expected: 2) {
                Self.bounded.forEach.occupied { Benchmark.consume($0) }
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
            Self.record("Buffer.Slab.Inline.init(_:)", expected: 1) {
                do {
                    let made = try Inline([1, 2])
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Inline make iterator by hand`() {
            Self.record("Buffer.Slab.Inline.makeIterator()", expected: 1) {
                var iterator: [Int].Iterator = Self.inline.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Inline iterable iterator by hand`() {
            Self.record("Buffer.Slab.Inline.iterableMakeIterator()", expected: 2) {
                var iterator = Self.inline.iterableMakeIterator()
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
        func `Small isSpilled by hand`() {
            Self.record("Buffer.Slab.Small.isSpilled", expected: 0) {
                Benchmark.consume(Self.small.isSpilled)
            }
        }

        @Test
        func `Header init by hand`() {
            Self.record("Buffer.Slab.Header.init(capacity:)", expected: 1) {
                Benchmark.consume(Slab.Header(capacity: 4).occupancy)
            }
        }

        @Test
        func `Header isEmpty by hand`() {
            Self.record("Buffer.Slab.Header.isEmpty", expected: 0) {
                Benchmark.consume(Self.header.isEmpty)
            }
        }

        @Test
        func `Header isFull by hand`() {
            Self.record("Buffer.Slab.Header.isFull", expected: 0) {
                Benchmark.consume(Self.header.isFull)
            }
        }

        @Test
        func `Header occupancy by hand`() {
            Self.record("Buffer.Slab.Header.occupancy", expected: 0) {
                Benchmark.consume(Self.header.occupancy)
            }
        }

        @Test
        func `Header isOccupied by hand`() {
            Self.record("Buffer.Slab.Header.isOccupied(at:)", expected: 0) {
                Benchmark.consume(Self.header.isOccupied(at: 0))
            }
        }

        @Test
        func `Header vacancy by hand`() {
            Self.record("Buffer.Slab.Header.vacancy(maximum:)", expected: 0) {
                Benchmark.consume(Self.header.vacancy(maximum: 4))
            }
        }

        @Test
        func `Static header init by hand`() {
            Self.record("Buffer.Slab.Header.Static.init()", expected: 0) {
                Benchmark.consume(Slab.Header.Static<1>().occupancy)
            }
        }

        @Test
        func `Static header isEmpty by hand`() {
            Self.record("Buffer.Slab.Header.Static.isEmpty", expected: 0) {
                Benchmark.consume(Self.fixed.isEmpty)
            }
        }

        @Test
        func `Static header isFull by hand`() {
            Self.record("Buffer.Slab.Header.Static.isFull", expected: 0) {
                Benchmark.consume(Self.fixed.isFull)
            }
        }

        @Test
        func `Static header occupancy by hand`() {
            Self.record("Buffer.Slab.Header.Static.occupancy", expected: 0) {
                Benchmark.consume(Self.fixed.occupancy)
            }
        }

        @Test
        func `Static header isOccupied by hand`() {
            Self.record("Buffer.Slab.Header.Static.isOccupied(at:)", expected: 0) {
                Benchmark.consume(Self.fixed.isOccupied(at: 0))
            }
        }

        @Test
        func `Static header vacancy by hand`() {
            Self.record("Buffer.Slab.Header.Static.vacancy(maximum:)", expected: 0) {
                Benchmark.consume(Self.fixed.vacancy(maximum: 4))
            }
        }

        @Test
        func `Slab static insert by hand`() {
            Self.record("Buffer.Slab.insert(_:at:header:storage:)", expected: 0) {
                Slab.insert(5, at: 0, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Slab.remove(at: 0, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Slab static remove by hand`() {
            Self.record("Buffer.Slab.remove(at:header:storage:)", expected: 0) {
                Slab.insert(6, at: 0, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Slab.remove(at: 0, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Slab static update by hand`() {
            Self.record("Buffer.Slab.update(at:with:header:storage:)", expected: 0) {
                Slab.insert(7, at: 0, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Slab.update(at: 0, with: 8, header: Self.header, storage: &Self.storage))
                Benchmark.consume(Slab.remove(at: 0, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Slab static for each by hand`() {
            Self.record("Buffer.Slab.forEach(header:storage:_:)", expected: 0) {
                Slab.forEach(header: Self.header, storage: Self.storage) { Benchmark.consume($0) }
            }
        }

        @Test
        func `Slab static vacancy by hand`() {
            Self.record("Buffer.Slab.vacancy(header:)", expected: 0) {
                Benchmark.consume(Slab.vacancy(header: Self.header))
            }
        }

        @Test
        func `Slab static deinitialize by hand`() {
            Self.record("Buffer.Slab.deinitialize(header:storage:)", expected: 3) {
                Slab.insert(9, at: 0, header: &Self.header, storage: &Self.storage)
                Slab.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Slab and bounded occupied by hand`() {
            Self.record("Property.Borrow.occupied(_: (Index::Index<Bit::Bit>) -> Void)", expected: 0) {
                Self.slab.forEach.occupied { Benchmark.consume($0) }
                Self.bounded.forEach.occupied { Benchmark.consume($0) }
            }
        }
    }
#endif
