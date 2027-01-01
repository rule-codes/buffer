#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Standard_Library_Extensions_Test_Support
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

    extension `Buffer.Linear Tests` {
        @Suite
        struct `Store Protocol` {
        }
    }

    extension `Buffer.Linear Tests`.`Store Protocol` {
        @Suite struct Regression {}
    }

    extension `Buffer.Linear Tests`.`Store Protocol`.Regression {

        @Test
        func `swapAt exchanges two interior elements through the generic Store Protocol seam`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(clamping: 4)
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
                minimumCapacity: .init(clamping: 4)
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
                minimumCapacity: .init(clamping: 4)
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
                minimumCapacity: .init(clamping: 4)
            )
            buffer.append(10)
            buffer.append(20)

            #expect(ledgeredCount(buffer) == .init(_unchecked: Cardinal(2)))
        }

        @Test(.hang)
        func `an index at the count is refused for a read, though the capacity holds it`() async {
            await #expect(processExitsWith: .failure) {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: .init(clamping: 4))
                buffer.append(10)
                buffer.append(20)
                _ = buffer[2]
            }
        }

        @Test(.hang)
        func `an index at the count is refused for a write, though the capacity holds it`() async {
            await #expect(processExitsWith: .failure) {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: .init(clamping: 4))
                buffer.append(10)
                buffer.append(20)
                buffer[2] = 7
            }
        }

        @Test(.hang)
        func `swapAt refuses an index at the count on either side`() async {
            await #expect(processExitsWith: .failure) {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: .init(clamping: 4))
                buffer.append(10)
                buffer.append(20)
                buffer.swapAt(0, 2)
            }
            await #expect(processExitsWith: .failure) {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: .init(clamping: 4))
                buffer.append(10)
                buffer.append(20)
                buffer.swapAt(2, 0)
            }
        }

        @Test
        func `the last element below the count is read, written and swapped`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: .init(clamping: 4))
            buffer.append(10)
            buffer.append(20)
            buffer[1] += 1
            #expect(buffer[1] == 21)
            buffer.swapAt(1, 0)
            #expect(buffer[0] == 21)
            #expect(buffer[1] == 10)
        }
    }
#endif
