#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Slots
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Slots = Buffer<
        Store.Split<
            Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<UInt8>,
            Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
        >
    >.Slots

    extension Allocations {
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var slots = Slots(capacity: 4, metadataInitial: 0)

        @Test
        func `Slots init by hand`() {
            Self.record("Buffer.Slots.init(capacity:metadataInitial:)", expected: 2) {
                Benchmark.consume(Slots(capacity: 4, metadataInitial: 0).capacity)
            }
        }

        @Test
        func `Slots header init by hand`() {
            Self.record("Buffer.Slots.Header.init(capacity:)", expected: 0) {
                Benchmark.consume(Slots.Header(capacity: 4).capacity)
            }
        }

        @Test
        func `Slots capacity by hand`() {
            Self.record("Buffer.Slots.capacity", expected: 0) { Benchmark.consume(Self.slots.capacity) }
        }

        @Test
        func `Slots clone by hand`() {
            Self.record("Buffer.Slots.clone()", expected: 2) { Benchmark.consume(Self.slots.clone().capacity) }
        }

        @Test
        func `Slots metadata by hand`() {
            Self.record("Buffer.Slots.subscript(metadata:)", expected: 0) {
                Self.slots[metadata: 1] = 1
                Benchmark.consume(Self.slots[metadata: 1])
                Self.slots[metadata: 1] = 0
            }
        }

        @Test
        func `Slots initialize by hand`() {
            Self.record("Buffer.Slots.initialize(to:at:)", expected: 0) {
                Self.slots.initialize(to: 5, at: 0)
                Benchmark.consume(Self.slots.move(at: 0))
            }
        }

        @Test
        func `Slots move by hand`() {
            Self.record("Buffer.Slots.move(at:)", expected: 0) {
                Self.slots.initialize(to: 6, at: 0)
                Benchmark.consume(Self.slots.move(at: 0))
            }
        }

        @Test
        func `Slots payload by hand`() {
            Self.record("Buffer.Slots.subscript(payload:)", expected: 0) {
                Self.slots.initialize(to: 7, at: 0)
                Benchmark.consume(Self.slots[payload: 0])
                Self.slots.deinitialize(at: 0)
            }
        }

        @Test
        func `Slots deinitialize by hand`() {
            Self.record("Buffer.Slots.deinitialize(at:)", expected: 0) {
                Self.slots.initialize(to: 8, at: 0)
                Self.slots.deinitialize(at: 0)
            }
        }

        @Test
        func `Slots deinitialize where by hand`() {
            Self.record("Buffer.Slots.deinitialize(where:)", expected: 0) {
                Self.slots.initialize(to: 9, at: 0)
                Self.slots[metadata: 0] = 1
                Self.slots.deinitialize(where: { (flag: UInt8) in flag == 1 })
                Self.slots[metadata: 0] = 0
            }
        }

        @Test
        func `Slots fill metadata by hand`() {
            Self.record("Buffer.Slots.fill(metadata:)", expected: 0) { Self.slots.fill(metadata: 0) }
        }

        @Test
        func `Slots fill payload by hand`() {
            Self.record("Buffer.Slots.fill(payload:)", expected: 0) {
                Self.slots.fill(payload: 1)
                Self.slots.deinitialize(where: { (_: UInt8) in true })
            }
        }

        @Test
        func `Slots unsafe pointer by hand`() {
            Self.record("Buffer.Slots.withUnsafePointer(_:)", expected: 0) {
                Benchmark.consume(unsafe Self.slots.withUnsafePointer { (pointer: UnsafePointer<UInt8>) in unsafe pointer[0] })
            }
        }

        @Test
        func `Slots unsafe mutable pointer by hand`() {
            Self.record("Buffer.Slots.withUnsafeMutablePointer(_:)", expected: 0) {
                Benchmark.consume(
                    unsafe Self.slots.withUnsafeMutablePointer { (pointer: UnsafeMutablePointer<UInt8>) in unsafe pointer[0] }
                )
            }
        }
    }
#endif
