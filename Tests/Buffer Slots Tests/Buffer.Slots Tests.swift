#if Slots
    import Buffer
    import Buffer_Slots
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Property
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

    private final class Tally {
        var destroyed: [Int] = []
    }

    private struct Token: ~Copyable {
        let id: Int
        let tally: Tally
        deinit { tally.destroyed.append(id) }
    }

    private typealias TokenSlots = Buffer<
        Store.Split<
            Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<UInt8>,
            Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Token>
        >
    >.Slots

    private func capacity(_ rawValue: UInt) -> Tagged<Int, Cardinal> {
        Tagged(rawValue)
    }

    private func slot(_ rawValue: UInt) -> Index<Int> {
        Index(_unchecked: Ordinal(rawValue))
    }

    @Suite
    struct `Buffer.Slots Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension `Buffer.Slots Tests`.Unit {

        @Test
        func `init creates buffer with requested capacity`() throws {
            let requestedCapacity = capacity(8)
            let buffer = try Slots(capacity: requestedCapacity, metadataInitial: 0x80)
            #expect(buffer.capacity == requestedCapacity)
        }

        @Test
        func `the payload pointer reads and writes the payload slots`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            buffer.fill(payload: 7)
            unsafe buffer.payloads { (payloads: UnsafeMutableBufferPointer<Int>) in
                unsafe payloads[2] += 1
            }
            #expect(try buffer.payload(at: slot(2)) == 8)
            #expect(try buffer.payload(at: slot(3)) == 7)
        }

        @Test
        func `metadata subscript reads initial value`() throws {
            let buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            #expect(try buffer.metadata(at: slot(0)) == 0x80)
        }

        @Test
        func `metadata subscript writes and reads back`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.set(metadata: 0x42, at: slot(2))
            #expect(try buffer.metadata(at: slot(2)) == 0x42)
        }

        @Test
        func `initialize and move round-trips element`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.initialize(to: 99, at: slot(1))
            let value = try buffer.move(at: slot(1))
            #expect(value == 99)
        }

        @Test
        func `initialize and deinitialize does not crash`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.initialize(to: 42, at: slot(0))
            try buffer.deinitialize(at: slot(0))
        }

        @Test
        func `payload subscript reads initialized element`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.initialize(to: 77, at: slot(2))
            #expect(try buffer.payload(at: slot(2)) == 77)
            try buffer.deinitialize(at: slot(2))
        }

        @Test
        func `payload subscript overwrites element`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.initialize(to: 10, at: slot(1))
            try buffer.set(payload: 20, at: slot(1))
            #expect(try buffer.payload(at: slot(1)) == 20)
            try buffer.deinitialize(at: slot(1))
        }

        @Test
        func `fill metadata overwrites all slots`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.set(metadata: 0x42, at: slot(0))
            try buffer.set(metadata: 0x43, at: slot(1))
            buffer.fill(metadata: 0xFF)
            #expect(try buffer.metadata(at: slot(0)) == 0xFF)
            #expect(try buffer.metadata(at: slot(1)) == 0xFF)
            #expect(try buffer.metadata(at: slot(2)) == 0xFF)
            #expect(try buffer.metadata(at: slot(3)) == 0xFF)
        }

        @Test
        func `fill payload writes all slots`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            buffer.fill(payload: 0)
            #expect(try buffer.payload(at: slot(0)) == 0)
            #expect(try buffer.payload(at: slot(1)) == 0)
            #expect(try buffer.payload(at: slot(2)) == 0)
            #expect(try buffer.payload(at: slot(3)) == 0)

            buffer.deinitialize(where: { _ in true })
        }

        @Test
        func `deinitialize where destroys the elements of the occupied slots alone`() throws {
            let tally = Tally()
            var buffer = try TokenSlots(capacity: 4, metadataInitial: 0x80)
            for id in [0, 3] {
                let slot = Index<Token>(_unchecked: Ordinal(UInt(id)))
                try buffer.initialize(to: Token(id: id, tally: tally), at: slot)
                try buffer.set(metadata: 0x01, at: slot)
            }
            buffer.deinitialize(where: { $0 == 0x01 })
            #expect(tally.destroyed == [0, 3])
        }

        @Test
        func `deinitialize where cleans up occupied slots`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)

            try buffer.initialize(to: 10, at: slot(0))
            try buffer.set(metadata: 0x01, at: slot(0))
            try buffer.initialize(to: 20, at: slot(2))
            try buffer.set(metadata: 0x02, at: slot(2))

            buffer.deinitialize(where: { $0 != 0x80 })
        }

        @Test
        func `withUnsafeBufferPointer provides contiguous access`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            try buffer.set(metadata: 0x42, at: slot(1))
            try buffer.set(metadata: 0x43, at: slot(3))

            let result = unsafe buffer.withUnsafeBufferPointer { ptr in
                (unsafe ptr[0], unsafe ptr[1], unsafe ptr[2], unsafe ptr[3])
            }
            #expect(result.0 == 0x80)
            #expect(result.1 == 0x42)
            #expect(result.2 == 0x80)
            #expect(result.3 == 0x43)
        }

        @Test
        func `withUnsafeMutableBufferPointer allows mutation`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)

            unsafe buffer.withUnsafeMutableBufferPointer { ptr in
                unsafe ptr[0] = 0xAA
                unsafe ptr[1] = 0xBB
            }
            #expect(try buffer.metadata(at: slot(0)) == 0xAA)
            #expect(try buffer.metadata(at: slot(1)) == 0xBB)
        }

    }

    extension `Buffer.Slots Tests`.`Edge Case` {

        @Test
        func `all metadata initially uniform`() throws {
            let buffer = try Slots(capacity: capacity(8), metadataInitial: 0x80)
            for i in UInt(0)..<8 {
                #expect(try buffer.metadata(at: slot(i)) == 0x80)
            }
        }

        @Test
        func `deinitialize where with no occupied slots is safe`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)

            buffer.deinitialize(where: { $0 != 0x80 })
        }

        @Test
        func `deinitialize where with all occupied slots`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x00)

            try buffer.initialize(to: 1, at: slot(0))
            try buffer.initialize(to: 2, at: slot(1))
            try buffer.initialize(to: 3, at: slot(2))
            try buffer.initialize(to: 4, at: slot(3))
            buffer.deinitialize(where: { $0 == 0x00 })
        }

        @Test
        func `fill metadata then selective overwrite`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            buffer.fill(metadata: 0xFF)
            try buffer.set(metadata: 0x42, at: slot(2))
            #expect(try buffer.metadata(at: slot(0)) == 0xFF)
            #expect(try buffer.metadata(at: slot(1)) == 0xFF)
            #expect(try buffer.metadata(at: slot(2)) == 0x42)
            #expect(try buffer.metadata(at: slot(3)) == 0xFF)
        }

        @Test
        func `move leaves slot uninitialized for reuse`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            let first = slot(0)

            try buffer.initialize(to: 100, at: first)
            let moved = try buffer.move(at: first)
            #expect(moved == 100)

            try buffer.initialize(to: 200, at: first)
            let moved2 = try buffer.move(at: first)
            #expect(moved2 == 200)
        }
    }

    extension `Buffer.Slots Tests`.Integration {

        @Test
        func `Swiss-table lifecycle — insert, probe, delete`() throws {
            let empty: UInt8 = 0x80
            var buffer = try Slots(capacity: capacity(8), metadataInitial: empty)

            let third = slot(3)
            try buffer.initialize(to: 100, at: third)
            try buffer.set(metadata: 0x42, at: third)

            #expect(try buffer.metadata(at: third) == 0x42)
            #expect(try buffer.payload(at: third) == 100)

            let removed = try buffer.move(at: third)
            try buffer.set(metadata: empty, at: third)
            #expect(removed == 100)
            #expect(try buffer.metadata(at: third) == empty)
        }

        @Test
        func `multiple slots occupied simultaneously`() throws {
            let empty: UInt8 = 0x80
            var buffer = try Slots(capacity: capacity(8), metadataInitial: empty)

            let slots: [(Index<Int>, Int, UInt8)] = [
                (slot(0), 10, 0x01),
                (slot(2), 20, 0x02),
                (slot(5), 50, 0x05),
                (slot(7), 70, 0x07),
            ]
            for (slot, value, h2) in slots {
                try buffer.initialize(to: value, at: slot)
                try buffer.set(metadata: h2, at: slot)
            }

            for (slot, value, h2) in slots {
                #expect(try buffer.metadata(at: slot) == h2)
                #expect(try buffer.payload(at: slot) == value)
            }

            #expect(try buffer.metadata(at: slot(1)) == empty)
            #expect(try buffer.metadata(at: slot(3)) == empty)
            #expect(try buffer.metadata(at: slot(4)) == empty)
            #expect(try buffer.metadata(at: slot(6)) == empty)

            buffer.deinitialize(where: { $0 != empty })
        }

        @Test
        func `metadata scan via withUnsafeBufferPointer`() throws {
            let empty: UInt8 = 0x80
            var buffer = try Slots(capacity: capacity(8), metadataInitial: empty)
            try buffer.set(metadata: 0x42, at: slot(1))
            try buffer.set(metadata: 0x42, at: slot(4))
            try buffer.set(metadata: 0x42, at: slot(6))

            let matches = unsafe buffer.withUnsafeBufferPointer { ptr in
                var result: [Int] = []
                for i in 0..<8 {
                    if unsafe ptr[i] == 0x42 {
                        result.append(i)
                    }
                }
                return result
            }
            #expect(matches == [1, 4, 6])
        }
    }

    extension `Buffer.Slots Tests`.Unit {

        @Test
        func `a new buffer holds the initial metadata in every slot`() throws {
            let buffer = try Slots(capacity: capacity(5), metadataInitial: 0x5A)
            var metadata: [UInt8] = []
            for position in 0..<5 {
                metadata.append(try buffer.metadata(at: slot(UInt(position))))
            }
            #expect(metadata == [0x5A, 0x5A, 0x5A, 0x5A, 0x5A])
        }

        @Test
        func `fill payload writes the value into every slot, and again over what is there`() throws {
            var buffer = try Slots(capacity: capacity(5), metadataInitial: 0x80)
            buffer.fill(payload: 7)
            var first: [Int] = []
            for position in 0..<5 {
                first.append(try buffer.payload(at: slot(UInt(position))))
            }
            #expect(first == [7, 7, 7, 7, 7])

            try buffer.set(payload: 99, at: slot(2))
            buffer.fill(payload: -3)
            var second: [Int] = []
            for position in 0..<5 {
                second.append(try buffer.payload(at: slot(UInt(position))))
            }
            #expect(second == [-3, -3, -3, -3, -3])
        }

        @Test
        func `fill metadata writes every slot each time it is called`() throws {
            var buffer = try Slots(capacity: capacity(5), metadataInitial: 0x80)
            buffer.fill(metadata: 0x11)
            try buffer.set(metadata: 0x42, at: slot(4))
            buffer.fill(metadata: 0x22)
            var metadata: [UInt8] = []
            for position in 0..<5 {
                metadata.append(try buffer.metadata(at: slot(UInt(position))))
            }
            #expect(metadata == [0x22, 0x22, 0x22, 0x22, 0x22])
        }

        @Test
        func `clone holds the same metadata and payload in every slot`() throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            buffer.fill(payload: 0)
            for position in 0..<4 {
                try buffer.set(metadata: UInt8(10 + position), at: slot(UInt(position)))
                try buffer.set(payload: 100 + position, at: slot(UInt(position)))
            }

            let copy = buffer.clone()

            let copyCapacity = copy.capacity
            #expect(copyCapacity == capacity(4))
            var metadata: [UInt8] = []
            var payload: [Int] = []
            for position in 0..<4 {
                metadata.append(try copy.metadata(at: slot(UInt(position))))
                payload.append(try copy.payload(at: slot(UInt(position))))
            }
            #expect(metadata == [10, 11, 12, 13])
            #expect(payload == [100, 101, 102, 103])
        }

        @Test
        func `clone and original change apart`() throws {
            var buffer = try Slots(capacity: capacity(2), metadataInitial: 0x80)
            buffer.fill(payload: 1)

            var copy = buffer.clone()
            try copy.set(metadata: 0x01, at: slot(0))
            try copy.set(payload: 50, at: slot(0))
            try buffer.set(metadata: 0x02, at: slot(1))
            try buffer.set(payload: 60, at: slot(1))

            let originalMetadata = [try buffer.metadata(at: slot(0)), try buffer.metadata(at: slot(1))] as [UInt8]
            let originalPayload = [try buffer.payload(at: slot(0)), try buffer.payload(at: slot(1))]
            let copyMetadata = [try copy.metadata(at: slot(0)), try copy.metadata(at: slot(1))] as [UInt8]
            let copyPayload = [try copy.payload(at: slot(0)), try copy.payload(at: slot(1))]
            #expect(originalMetadata == [0x80, 0x02])
            #expect(originalPayload == [1, 60])
            #expect(copyMetadata == [0x01, 0x80])
            #expect(copyPayload == [50, 1])
        }
    }

    extension `Buffer.Slots Tests`.`Edge Case` {

        @Test
        func `a buffer of no slots can be made, filled and cloned`() throws {
            var buffer = try Slots(capacity: capacity(0), metadataInitial: 0x80)
            buffer.fill(metadata: 0x01)
            buffer.fill(payload: 1)
            let copy = buffer.clone()
            let copyCapacity = copy.capacity
            #expect(copyCapacity == capacity(0))
        }

        @Test
        func `a buffer of no slots gives its lanes as empty buffers`() throws {
            var buffer = try Slots(capacity: capacity(0), metadataInitial: 0x80)
            let read = unsafe buffer.withUnsafeBufferPointer { $0.count }
            let written = unsafe buffer.withUnsafeMutableBufferPointer { $0.count }
            let payloads = unsafe buffer.payloads { (payloads: UnsafeMutableBufferPointer<Int>) in payloads.count }
            #expect([read, written, payloads] == [0, 0, 0])
        }

        @Test
        func `the lanes hold exactly the slots asked for`() throws {
            var buffer = try Slots(capacity: capacity(5), metadataInitial: 0x80)
            let read = unsafe buffer.withUnsafeBufferPointer { $0.count }
            let written = unsafe buffer.withUnsafeMutableBufferPointer { $0.count }
            let payloads = unsafe buffer.payloads { (payloads: UnsafeMutableBufferPointer<Int>) in payloads.count }
            #expect([read, written, payloads] == [5, 5, 5])
        }

        @Test(arguments: [4, UInt.max])
        func `every access outside the slots throws`(position: UInt) throws {
            var buffer = try Slots(capacity: capacity(4), metadataInitial: 0x80)
            let outside = slot(position)
            #expect(throws: Slots.Error.bounds) { try buffer.metadata(at: outside) }
            #expect(throws: Slots.Error.bounds) { try buffer.set(metadata: 1, at: outside) }
            #expect(throws: Slots.Error.bounds) { try buffer.payload(at: outside) }
            #expect(throws: Slots.Error.bounds) { try buffer.set(payload: 1, at: outside) }
            #expect(throws: Slots.Error.bounds) { try buffer.initialize(to: 1, at: outside) }
            #expect(throws: Slots.Error.bounds) { try buffer.move(at: outside) }
            #expect(throws: Slots.Error.bounds) { try buffer.deinitialize(at: outside) }
        }

        @Test
        func `slots whose elements or metadata do not fit in the address space throw`() {
            typealias Wide = Buffer<
                Store.Split<
                    Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>,
                    Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<UInt8>
                >
            >.Slots
            let count = UInt(Int.max) / 4
            #expect(throws: Slots.Error.overflow) { _ = try Slots(capacity: Tagged(count), metadataInitial: 0) }
            #expect(throws: Wide.Error.overflow) { _ = try Wide(capacity: Tagged(count), metadataInitial: 0) }
        }
    }
#endif
