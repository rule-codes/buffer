#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    extension `Buffer.Linear Tests` {
        @Suite
        struct `Static Methods` {
            @Suite struct Unit {}
        }
    }

    extension `Buffer.Linear Tests`.`Static Methods` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Linear Tests`.`Static Methods`.Unit {

        @Test
        func `append increments count and stores element`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(8))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                10,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                20,
                header: &header,
                storage: &storage
            )

            #expect(header.count == .init(_unchecked: Cardinal(2)))

            let b = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.remove(
                from: .back,
                header: &header,
                storage: &storage
            )
            let a = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.remove(
                from: .back,
                header: &header,
                storage: &storage
            )
            #expect(a == 10)
            #expect(b == 20)

            storage.initialization = .empty
        }

        @Test
        func `removeFirst removes first and shifts`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(8))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                10,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                20,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                30,
                header: &header,
                storage: &storage
            )

            let first = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                .remove(from: .front, header: &header, storage: &storage)
            #expect(first == 10)
            #expect(header.count == .init(_unchecked: Cardinal(2)))

            let second = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                .remove(from: .front, header: &header, storage: &storage)
            #expect(second == 20)

            let third = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                .remove(from: .front, header: &header, storage: &storage)
            #expect(third == 30)

            #expect(header.isEmpty)
            storage.initialization = .empty
        }

        @Test
        func `consumeBack removes last element`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(8))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                10,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                20,
                header: &header,
                storage: &storage
            )

            let last = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                .remove(from: .back, header: &header, storage: &storage)
            #expect(last == 20)
            #expect(header.count == .one)

            let first = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                .remove(from: .back, header: &header, storage: &storage)
            #expect(first == 10)
            #expect(header.isEmpty)

            storage.initialization = .empty
        }

        @Test
        func `deinitializeAll clears everything`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(8))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                1,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                2,
                header: &header,
                storage: &storage
            )
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                3,
                header: &header,
                storage: &storage
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.deinitialize(
                header: &header,
                storage: &storage
            )

            #expect(header.isEmpty)
        }

        @Test
        func `initialization stays .one for linear`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(8))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            #expect(header.initialization == .empty)

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                42,
                header: &header,
                storage: &storage
            )
            switch header.initialization {
            case .one(let range):
                #expect(range.lowerBound == .init(_unchecked: Ordinal(0)))
                #expect(range.upperBound == .init(_unchecked: Ordinal(1)))

            default:
                Issue.record("Expected .one")
            }

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.deinitialize(
                header: &header,
                storage: &storage
            )
        }
    }

    extension `Buffer.Linear Tests`.`Static Methods`.`Edge Case` {

        @Test
        func `append then consumeBack round-trips single element`() {
            let cap: Tagged<Int, Cardinal> = .init(_unchecked: Cardinal(4))
            var header = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Header(
                capacity: cap
            )
            var storage = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>.create(
                minimumCapacity: cap
            )

            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.append(
                42,
                header: &header,
                storage: &storage
            )
            let v = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.remove(
                from: .back,
                header: &header,
                storage: &storage
            )
            #expect(v == 42)
            #expect(header.isEmpty)

            storage.initialization = .empty
        }
    }
#endif
