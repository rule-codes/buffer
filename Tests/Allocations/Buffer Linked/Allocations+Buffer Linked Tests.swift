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

    private func filled() throws -> Linked {
        var made = try Linked(minimumCapacity: 4)
        made.push(1, to: .back)
        made.push(2, to: .back)
        return made
    }

    extension Allocations {

        @Test
        func `Linked count by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.count", expected: 0) { Benchmark.consume(linked.count) }
        }

        @Test
        func `Linked capacity by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.capacity", expected: 0) { Benchmark.consume(linked.capacity) }
        }

        @Test
        func `Linked isEmpty by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.isEmpty", expected: 0) { Benchmark.consume(linked.isEmpty) }
        }

        @Test
        func `Linked isFull by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.isFull", expected: 0) { Benchmark.consume(linked.isFull) }
        }

        @Test
        func `Linked first by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.first()", expected: 0) { Benchmark.consume(linked.first()) }
        }

        @Test
        func `Linked last by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.last()", expected: 0) { Benchmark.consume(linked.last()) }
        }

        @Test
        func `Linked peek by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.peek(at:_:)", expected: 0) {
                Benchmark.consume(linked.peek(at: .back) { $0 })
            }
        }

        @Test
        func `Linked for each by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.forEach(_:)", expected: 0) { linked.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Linked for each from by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.forEach(from:_:)", expected: 0) {
                linked.forEach(from: .back) { Benchmark.consume($0) }
            }
        }

        @Test
        func `Linked make iterator by hand`() throws {
            let linked = try filled()
            Self.record("Buffer.Linked.iterator()", expected: 2) {
                var iterator = linked.iterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linked insert by hand`() throws {
            var scratch = try Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.insert(_:at:)", expected: 0) {
                do { try scratch.insert(3, at: .back) } catch {}
                Benchmark.consume(scratch.remove(from: .front))
            }
        }

        @Test
        func `Linked remove by hand`() throws {
            var scratch = try Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.remove(from:)", expected: 0) {
                do { try scratch.insert(4, at: .front) } catch {}
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linked remove all by hand`() throws {
            var scratch = try Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.removeAll()", expected: 0) {
                do { try scratch.insert(5, at: .back) } catch {}
                scratch.removeAll()
            }
        }

        @Test
        func `Node init by hand`() {
            Self.record("Buffer.Node.init(element:links:)", expected: 0) {
                let node = Buffer<Int>.Node<2>(element: 1, links: [nil, nil])
                Benchmark.consume(node.element)
            }
        }

        @Test
        func `Linked push by hand`() throws {
            var scratch = try Linked(minimumCapacity: 4)
            var sharedScratch = try SharedLinked(minimumCapacity: 4)
            Self.record("Buffer.Linked.push(_: E, to: Buffer.Position)", expected: 0) {
                scratch.push(3, to: .back)
                Benchmark.consume(scratch.remove(from: .back))
                sharedScratch.push(3, to: .back)
                Benchmark.consume(sharedScratch.remove(from: .back))
            }
        }

        @Test
        func `Linked init by hand`() {
            Self.record("Buffer.Linked.init() where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>", expected: 3) {
                Benchmark.consume(Linked().capacity)
            }
        }

        @Test
        func `Linked init minimum capacity by hand`() {
            Self.record("Buffer.Linked.init(minimumCapacity: Index<E>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>", expected: 3) {
                do {
                    Benchmark.consume(try Linked(minimumCapacity: 4).capacity)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked reserve minimum by hand`() throws {
            var scratch = try Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(minimum: Index<E>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>", expected: 0) {
                do {
                    try scratch.reserve(minimum: 4)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked reserve additional by hand`() throws {
            var scratch = try Linked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(additional: Index<E>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>", expected: 0) {
                do {
                    try scratch.reserve(additional: 1)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked shared init by hand`() {
            Self.record("Buffer.Linked.init() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared", expected: 4) {
                Benchmark.consume(SharedLinked().capacity)
            }
        }

        @Test
        func `Linked shared init minimum capacity by hand`() {
            Self.record("Buffer.Linked.init(minimumCapacity: Index<E>.Count) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared", expected: 4) {
                do {
                    Benchmark.consume(try SharedLinked(minimumCapacity: 4).capacity)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked shared reserve minimum by hand`() throws {
            var scratch = try SharedLinked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(minimum: Index<E>.Count) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared", expected: 0) {
                do {
                    try scratch.reserve(minimum: 4)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked shared reserve additional by hand`() throws {
            var scratch = try SharedLinked(minimumCapacity: 4)
            Self.record("Buffer.Linked.reserve(additional: Index<E>.Count) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared", expected: 0) {
                do {
                    try scratch.reserve(additional: 1)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }
    }
#endif
