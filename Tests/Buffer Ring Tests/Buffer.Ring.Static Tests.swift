#if Ring
    import Buffer_Ring
    import Buffer_Test_Support
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Property
    import Storage
    import Store
    import Tagged
    import Testing

    @Suite
    struct `Buffer.Ring.Static Tests` {
        @Suite struct Unit {}
    }

    extension `Buffer.Ring.Static Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Ring.Static Tests`.Unit {

        @Test
        func `pushBack/popFront FIFO ordering`() {
            let cap: Tagged<Int, Cardinal> = 4
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                10,
                to: .back,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                20,
                to: .back,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                30,
                to: .back,
                header: &header,
                storage: &storage
            )

            #expect(header.count.underlying.rawValue == 3)

            let a = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            let b = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            let c = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )

            #expect(a == 10)
            #expect(b == 20)
            #expect(c == 30)
            let headerIsEmpty = header.isEmpty
            #expect(headerIsEmpty)

            storage.initialization = .empty
        }

        @Test
        func `pushFront/popBack ordering`() {
            let cap: Tagged<Int, Cardinal> = 4
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                10,
                to: .front,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                20,
                to: .front,
                header: &header,
                storage: &storage
            )

            let a = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .back,
                header: &header,
                storage: &storage
            )
            let b = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .back,
                header: &header,
                storage: &storage
            )

            #expect(a == 10)
            #expect(b == 20)
            let headerIsEmpty = header.isEmpty
            #expect(headerIsEmpty)

            storage.initialization = .empty
        }

        @Test
        func `physicalSlot logical-to-physical mapping`() {
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: 8
            )
            header.head = 5
            header.count = 4

            let p0 = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.slot(
                forLogical: 0,
                header: header
            )
            #expect(p0 == 5)

            let p3 = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.slot(
                forLogical: 3,
                header: header
            )
            #expect(p3 == 0)
        }

        @Test
        func `deinitializeAll clears everything`() {
            let cap: Tagged<Int, Cardinal> = 4
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                1,
                to: .back,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                2,
                to: .back,
                header: &header,
                storage: &storage
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.deinitialize(
                header: &header,
                storage: &storage
            )

            let headerIsEmpty = header.isEmpty
            #expect(headerIsEmpty)
            #expect(header.head == 0)
        }

        @Test
        func `initialization sync through operations`() {
            let cap: Tagged<Int, Cardinal> = 4
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            #expect(header.initialization == .empty)

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                42,
                to: .back,
                header: &header,
                storage: &storage
            )
            switch header.initialization {
            case .one: break
            default: Issue.record("Expected .one")
            }

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                43,
                to: .back,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                44,
                to: .back,
                header: &header,
                storage: &storage
            )
            _ = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            _ = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                45,
                to: .back,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                46,
                to: .back,
                header: &header,
                storage: &storage
            )

            switch header.initialization {
            case .two: break
            default: Issue.record("Expected .two for wrapped state")
            }

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.deinitialize(
                header: &header,
                storage: &storage
            )
            #expect(header.initialization == .empty)
        }
    }

    extension `Buffer.Ring.Static Tests`.`Edge Case` {

        @Test
        func `wrap-around correctness`() {
            let cap: Tagged<Int, Cardinal> = 4
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            var i = 0
            while i < 4 {
                Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                    i,
                    to: .back,
                    header: &header,
                    storage: &storage
                )
                i += 1
            }
            let headerIsFull = header.isFull
            #expect(headerIsFull)

            _ = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            _ = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                100,
                to: .back,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                200,
                to: .back,
                header: &header,
                storage: &storage
            )

            let a = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            let b = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            let c = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            let d = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )

            #expect(a == 2)
            #expect(b == 3)
            #expect(c == 100)
            #expect(d == 200)

            storage.initialization = .empty
        }

        @Test
        func `pushBack and popFront on single-slot storage`() {
            let cap: Tagged<Int, Cardinal> = 1
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.push(
                42,
                to: .back,
                header: &header,
                storage: &storage
            )
            let headerIsFull = header.isFull
            #expect(headerIsFull)
            let v = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.pop(
                from: .front,
                header: &header,
                storage: &storage
            )
            #expect(v == 42)
            let headerIsEmpty = header.isEmpty
            #expect(headerIsEmpty)

            storage.initialization = .empty
        }
    }
#endif
