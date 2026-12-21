#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linked
    import Buffer_Sharing
    import Index
    import Memory
    import Storage
    import Store
    import Testing

    private typealias Linked = Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Int>.Node<2>>>.Linked<2>
    private typealias SharedLinked =
        Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Int>.Node<2>>>.Shared>.Linked<2>

    extension Allocations {
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var linked: Linked = {
            var made = Linked(minimumCapacity: 4)
            do { try made.insert(1, at: .back) } catch {}
            do { try made.insert(2, at: .back) } catch {}
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var scratch = Linked(minimumCapacity: 4)

        @Test
        func `Linked init by hand`() {
            Self.record("Buffer.Linked.init(minimumCapacity:)", expected: 7) {
                Benchmark.consume(Linked(minimumCapacity: 4).capacity)
                Benchmark.consume(SharedLinked(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Linked count by hand`() {
            Self.record("Buffer.Linked.count", expected: 0) { Benchmark.consume(Self.linked.count) }
        }

        @Test
        func `Linked capacity by hand`() {
            Self.record("Buffer.Linked.capacity", expected: 0) { Benchmark.consume(Self.linked.capacity) }
        }

        @Test
        func `Linked isEmpty by hand`() {
            Self.record("Buffer.Linked.isEmpty", expected: 0) { Benchmark.consume(Self.linked.isEmpty) }
        }

        @Test
        func `Linked isFull by hand`() {
            Self.record("Buffer.Linked.isFull", expected: 0) { Benchmark.consume(Self.linked.isFull) }
        }

        @Test
        func `Linked first by hand`() {
            Self.record("Buffer.Linked.first()", expected: 0) { Benchmark.consume(Self.linked.first()) }
        }

        @Test
        func `Linked last by hand`() {
            Self.record("Buffer.Linked.last()", expected: 0) { Benchmark.consume(Self.linked.last()) }
        }

        @Test
        func `Linked peek by hand`() {
            Self.record("Buffer.Linked.peek(at:_:)", expected: 0) {
                Benchmark.consume(Self.linked.peek(at: .back) { $0 })
            }
        }

        @Test
        func `Linked for each by hand`() {
            Self.record("Buffer.Linked.forEach(_:)", expected: 0) { Self.linked.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Linked for each from by hand`() {
            Self.record("Buffer.Linked.forEach(from:_:)", expected: 0) {
                Self.linked.forEach(from: .back) { Benchmark.consume($0) }
            }
        }

        @Test
        func `Linked make iterator by hand`() {
            Self.record("Buffer.Linked.iterator()", expected: 2) {
                var iterator = Self.linked.iterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linked insert by hand`() {
            Self.record("Buffer.Linked.insert(_:at:)", expected: 0) {
                do { try Self.scratch.insert(3, at: .back) } catch {}
                Benchmark.consume(Self.scratch.remove(from: .front))
            }
        }

        @Test
        func `Linked remove by hand`() {
            Self.record("Buffer.Linked.remove(from:)", expected: 0) {
                do { try Self.scratch.insert(4, at: .front) } catch {}
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Linked remove all by hand`() {
            Self.record("Buffer.Linked.removeAll()", expected: 0) {
                do { try Self.scratch.insert(5, at: .back) } catch {}
                Self.scratch.removeAll()
            }
        }

        @Test
        func `Linked reserve minimum by hand`() {
            Self.record("Buffer.Linked.reserve(minimum:)", expected: 0) { Self.scratch.reserve(minimum: 2) }
        }

        @Test
        func `Linked reserve additional by hand`() {
            Self.record("Buffer.Linked.reserve(additional:)", expected: 0) { Self.scratch.reserve(additional: 1) }
        }

        @Test
        func `Node init by hand`() {
            Self.record("Buffer.Node.init(element:links:)", expected: 0) {
                let node = Buffer<Int>.Node<2>(element: 1, links: [nil, nil])
                Benchmark.consume(node.element)
            }
        }

        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var sharedScratch = SharedLinked(minimumCapacity: 4)

        @Test
        func `Linked init count by hand`() {
            Self.record("Buffer.Linked.init(minimumCapacity: Index<E>.Count)", expected: 7) {
                Benchmark.consume(Linked(minimumCapacity: 4).capacity)
                Benchmark.consume(SharedLinked(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Linked reserve minimum count by hand`() {
            Self.record("Buffer.Linked.reserve(minimum: Index<E>.Count)", expected: 0) {
                Self.scratch.reserve(minimum: 4)
                Self.sharedScratch.reserve(minimum: 4)
            }
        }

        @Test
        func `Linked reserve additional count by hand`() {
            Self.record("Buffer.Linked.reserve(additional: Index<E>.Count)", expected: 0) {
                Self.scratch.reserve(additional: 1)
                Self.sharedScratch.reserve(additional: 1)
            }
        }

        @Test
        func `Linked push by hand`() {
            Self.record("Buffer.Linked.push(_: E, to: Buffer.Position)", expected: 0) {
                Self.scratch.push(3, to: .back)
                do { Benchmark.consume(try Self.scratch.remove(from: .back)) } catch {}
                Self.sharedScratch.push(3, to: .back)
                do { Benchmark.consume(try Self.sharedScratch.remove(from: .back)) } catch {}
            }
        }
    }
#endif
