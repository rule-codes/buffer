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

    private func filled() -> Linked {
        var made = Linked(minimumCapacity: 4)
        made.push(1, to: .back)
        made.push(2, to: .back)
        return made
    }

    extension Allocations {
        @Test
        func `Linked init by hand`() {
            Self.record("Buffer.Linked.init(minimumCapacity:)", expected: 7) {
                Benchmark.consume(Linked(minimumCapacity: 4).capacity)
                Benchmark.consume(SharedLinked(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Linked count by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.count", expected: 0) { Benchmark.consume(linked.count) }
        }

        @Test
        func `Linked capacity by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.capacity", expected: 0) { Benchmark.consume(linked.capacity) }
        }

        @Test
        func `Linked isEmpty by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.isEmpty", expected: 0) { Benchmark.consume(linked.isEmpty) }
        }

        @Test
        func `Linked isFull by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.isFull", expected: 0) { Benchmark.consume(linked.isFull) }
        }

        @Test
        func `Linked first by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.first()", expected: 0) { Benchmark.consume(linked.first()) }
        }

        @Test
        func `Linked last by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.last()", expected: 0) { Benchmark.consume(linked.last()) }
        }

        @Test
        func `Linked peek by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.peek(at:_:)", expected: 0) {
                Benchmark.consume(linked.peek(at: .back) { $0 })
            }
        }

        @Test
        func `Linked for each by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.forEach(_:)", expected: 0) { linked.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Linked for each from by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.forEach(from:_:)", expected: 0) {
                linked.forEach(from: .back) { Benchmark.consume($0) }
            }
        }

        @Test
        func `Linked make iterator by hand`() {
            let linked = filled()
            Self.record("Buffer.Linked.iterator()", expected: 2) {
                var iterator = linked.iterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linked insert by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.insert(_:at:)", expected: 0) {
                do { try scratch.insert(3, at: .back) } catch {}
                Benchmark.consume(scratch.remove(from: .front))
            }
        }

        @Test
        func `Linked remove by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.remove(from:)", expected: 0) {
                do { try scratch.insert(4, at: .front) } catch {}
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linked remove all by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.removeAll()", expected: 0) {
                do { try scratch.insert(5, at: .back) } catch {}
                scratch.removeAll()
            }
        }

        @Test
        func `Linked reserve minimum by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(minimum:)", expected: 0) { scratch.reserve(minimum: 2) }
        }

        @Test
        func `Linked reserve additional by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(additional:)", expected: 0) { scratch.reserve(additional: 1) }
        }

        @Test
        func `Node init by hand`() {
            Self.record("Buffer.Node.init(element:links:)", expected: 0) {
                let node = Buffer<Int>.Node<2>(element: 1, links: [nil, nil])
                Benchmark.consume(node.element)
            }
        }

        @Test
        func `Linked init count by hand`() {
            Self.record("Buffer.Linked.init(minimumCapacity: Index<E>.Count)", expected: 7) {
                Benchmark.consume(Linked(minimumCapacity: 4).capacity)
                Benchmark.consume(SharedLinked(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Linked reserve minimum count by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            var sharedScratch = SharedLinked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(minimum: Index<E>.Count)", expected: 0) {
                scratch.reserve(minimum: 4)
                sharedScratch.reserve(minimum: 4)
            }
        }

        @Test
        func `Linked reserve additional count by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            var sharedScratch = SharedLinked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(additional: Index<E>.Count)", expected: 0) {
                scratch.reserve(additional: 1)
                sharedScratch.reserve(additional: 1)
            }
        }

        @Test
        func `Linked push by hand`() {
            var scratch = Linked(minimumCapacity: 4)
            var sharedScratch = SharedLinked(minimumCapacity: 4)
            Self.record("Buffer.Linked.push(_: E, to: Buffer.Position)", expected: 0) {
                scratch.push(3, to: .back)
                Benchmark.consume(scratch.remove(from: .back))
                sharedScratch.push(3, to: .back)
                Benchmark.consume(sharedScratch.remove(from: .back))
            }
        }
    }
#endif
