#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Allocator
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    private func exerciseSeamSwap<S>(
        _ store: inout S,
        _ i: Index<S.Element>,
        _ j: Index<S.Element>
    ) where S: Store.`Protocol`, S: ~Copyable {
        store.swapAt(i, j)
    }

    private func ledgeredCount<S>(_ store: borrowing S) -> Tagged<S.Element, Cardinal>
    where S: Store.Ledgered.`Protocol`, S: ~Copyable {
        store.initialization.count
    }

    @Suite
    struct LinearStoreProtocolTests {
    }

    extension LinearStoreProtocolTests {
        @Suite struct Regression {}
    }

    extension LinearStoreProtocolTests.Regression {

        @Test
        func `swapAt exchanges two interior elements through the generic Store Protocol seam`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            buffer.append(10)
            buffer.append(20)
            buffer.append(30)

            exerciseSeamSwap(&buffer, Index<Int>(_unchecked: Ordinal(0)), Index<Int>(_unchecked: Ordinal(1)))

            #expect(buffer[Index<Int>(_unchecked: Ordinal(0))] == 20)
            #expect(buffer[Index<Int>(_unchecked: Ordinal(1))] == 10)
            #expect(buffer[Index<Int>(_unchecked: Ordinal(2))] == 30)
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
        }

        @Test
        func `swapAt with equal indices is a no-op`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            buffer.append(10)
            buffer.append(20)

            exerciseSeamSwap(&buffer, Index<Int>(_unchecked: Ordinal(1)), Index<Int>(_unchecked: Ordinal(1)))

            #expect(buffer[Index<Int>(_unchecked: Ordinal(0))] == 10)
            #expect(buffer[Index<Int>(_unchecked: Ordinal(1))] == 20)
        }

        @Test
        func `swapAt at the trailing slot still works through the seam`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            buffer.append(10)
            buffer.append(20)
            buffer.append(30)

            exerciseSeamSwap(&buffer, Index<Int>(_unchecked: Ordinal(1)), Index<Int>(_unchecked: Ordinal(2)))

            #expect(buffer[Index<Int>(_unchecked: Ordinal(1))] == 30)
            #expect(buffer[Index<Int>(_unchecked: Ordinal(2))] == 20)
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
        }

        @Test
        func `ledgered conformance exposes the linear prefix to generic consumers`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            buffer.append(10)
            buffer.append(20)

            #expect(ledgeredCount(buffer) == .init(_unchecked: Cardinal(2)))
        }
    }
#endif
