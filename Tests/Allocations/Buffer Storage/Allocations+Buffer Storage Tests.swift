#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Storage
    import Index
    import Memory
    import Storage
    import Testing

    extension Allocations {

        @Test
        func `Generational occupied by hand`() throws {
            var pool = try Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Int>(slotCapacity: 4)
            _ = pool.insert(1)
            Self.record("Storage.Generational.occupied(from:)", expected: 0) {
                Benchmark.consume(pool.occupied(from: 0))
            }
        }
    }
#endif
