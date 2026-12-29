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
        @Test
        func `Slots init by hand`() {
            Self.record("Buffer.Slots.init(capacity:metadataInitial:)", expected: 2) {
                do throws(Slots.Error) {
                    Benchmark.consume(try Slots(capacity: 4, metadataInitial: 0).capacity)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Slots header init by hand`() {
            Self.record("Buffer.Slots.Header.init(capacity:)", expected: 0) {
                Benchmark.consume(Slots.Header(capacity: 4).capacity)
            }
        }

        @Test
        func `Slots capacity by hand`() throws {
            let slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.capacity", expected: 0) { Benchmark.consume(slots.capacity) }
        }

        @Test
        func `Slots clone by hand`() throws {
            let slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.clone()", expected: 2) { Benchmark.consume(slots.clone().capacity) }
        }

        @Test
        func `Slots metadata by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.metadata(at:)", expected: 0) {
                do { try slots.set(metadata: 1, at: 1) } catch {}
                do { Benchmark.consume(try slots.metadata(at: 1)) } catch {}
                do { try slots.set(metadata: 0, at: 1) } catch {}
            }
        }

        @Test
        func `Slots initialize by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.initialize(to:at:)", expected: 0) {
                do { try slots.initialize(to: 5, at: 0) } catch {}
                do { Benchmark.consume(try slots.move(at: 0)) } catch {}
            }
        }

        @Test
        func `Slots move by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.move(at:)", expected: 0) {
                do { try slots.initialize(to: 6, at: 0) } catch {}
                do { Benchmark.consume(try slots.move(at: 0)) } catch {}
            }
        }

        @Test
        func `Slots payload by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.payload(at:)", expected: 0) {
                do { try slots.initialize(to: 7, at: 0) } catch {}
                do { Benchmark.consume(try slots.payload(at: 0)) } catch {}
                do { try slots.deinitialize(at: 0) } catch {}
            }
        }

        @Test
        func `Slots deinitialize by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.deinitialize(at:)", expected: 0) {
                do { try slots.initialize(to: 8, at: 0) } catch {}
                do { try slots.deinitialize(at: 0) } catch {}
            }
        }

        @Test
        func `Slots deinitialize where by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.deinitialize(where:)", expected: 0) {
                do { try slots.initialize(to: 9, at: 0) } catch {}
                do { try slots.set(metadata: 1, at: 0) } catch {}
                slots.deinitialize(where: { (flag: UInt8) in flag == 1 })
                do { try slots.set(metadata: 0, at: 0) } catch {}
            }
        }

        @Test
        func `Slots fill metadata by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.fill(metadata:)", expected: 0) { slots.fill(metadata: 0) }
        }

        @Test
        func `Slots fill payload by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.fill(payload:)", expected: 0) {
                slots.fill(payload: 1)
                slots.deinitialize(where: { (_: UInt8) in true })
            }
        }

        @Test
        func `Slots unsafe pointer by hand`() throws {
            let slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe slots.withUnsafeBufferPointer { (pointer: UnsafeBufferPointer<UInt8>) in unsafe pointer[0] })
            }
        }

        @Test
        func `Slots unsafe mutable pointer by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.withUnsafeMutableBufferPointer(_:)", expected: 0) {
                Benchmark.consume(
                    unsafe slots.withUnsafeMutableBufferPointer { (pointer: UnsafeMutableBufferPointer<UInt8>) in unsafe pointer[0] }
                )
            }
        }

        @Test
        func `Slots set by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            Self.record("Buffer.Slots.set(metadata:at:)", expected: 0) {
                do { try slots.set(metadata: 1, at: 1) } catch {}
            }
            Self.record("Buffer.Slots.set(payload:at:)", expected: 0) {
                do { try slots.set(payload: 1, at: 1) } catch {}
            }
        }

        @Test
        func `Slots payloads by hand`() throws {
            var slots = try Slots(capacity: 4, metadataInitial: 0)
            slots.fill(payload: 1)
            Self.record("Buffer.Slots.payloads(_:)", expected: 0) {
                Benchmark.consume(unsafe slots.payloads { (pointer: UnsafeMutableBufferPointer<Int>) in unsafe pointer[0] })
            }
        }
    }
#endif
