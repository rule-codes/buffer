#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Index
    import Store
    import Testing

    private struct Counted: Buffer<Int>.`Protocol` {
        typealias Element = Int
        var count: Index<Int>.Count
    }

    extension Allocations {
        private static let values = [1, 2, 3]
        private static let counted = Counted(count: 2)

        @Test
        func `Capacity init by hand`() {
            Self.record("Buffer.Capacity.init(_:)", expected: 0) {
                Benchmark.consume(Buffer<Int>.Capacity<Int>(4).count)
            }
        }

        @Test
        func `Slice init by hand`() {
            Self.record("Buffer.Slice.init(_:)", expected: 0) {
                let slice = Buffer<Int>.Slice<Int>(Self.values.span)
                Benchmark.consume(slice.count)
            }
        }

        @Test
        func `Slice count by hand`() {
            Self.record("Buffer.Slice.count", expected: 0) {
                Benchmark.consume(Buffer<Int>.Slice<Int>(Self.values.span).count)
            }
        }

        @Test
        func `Slice isEmpty by hand`() {
            Self.record("Buffer.Slice.isEmpty", expected: 0) {
                Benchmark.consume(Buffer<Int>.Slice<Int>(Self.values.span).isEmpty)
            }
        }

        @Test
        func `Slice span by hand`() {
            Self.record("Buffer.Slice.span()", expected: 0) {
                let slice = Buffer<Int>.Slice<Int>(Self.values.span)
                Benchmark.consume(slice.span().count)
            }
        }

        @Test
        func `Slice extracting by hand`() {
            Self.record("Buffer.Slice.extracting(_:)", expected: 0) {
                let slice = Buffer<Int>.Slice<Int>(Self.values.span)
                Benchmark.consume(slice.extracting(0..<2)?.count)
            }
        }

        @Test
        func `Storage init by hand`() {
            Self.record("Buffer.Storage.init(base:)", expected: 0) {
                let storage = Buffer<Int>.Storage<Store.Inline<Int, 4>>(base: Store.Inline<Int, 4>())
                Benchmark.consume(storage.capacity.count)
            }
        }

        @Test
        func `Protocol isEmpty by hand`() {
            Self.record("Buffer.`Protocol`.isEmpty", expected: 0) { Benchmark.consume(Self.counted.isEmpty) }
        }

        @Test
        func `Protocol occupied by hand`() {
            Self.record("Buffer.`Protocol`.occupied(from:)", expected: 0) { Benchmark.consume(Self.counted.occupied(from: 1)) }
        }
    }
#endif
