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

    @Suite
    struct `Buffer.Linear Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Buffer.Linear Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Linear Tests`.Unit {

        @Test
        func `append and remove from the front`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            buffer.append(10)
            buffer.append(20)
            buffer.append(30)

            #expect(buffer.remove(from: .front) == 10)
            #expect(buffer.remove(from: .front) == 20)
            #expect(buffer.remove(from: .front) == 30)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `append and remove from the back`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            buffer.append(10)
            buffer.append(20)
            buffer.append(30)

            #expect(buffer.remove(from: .back) == 30)
            #expect(buffer.remove(from: .back) == 20)
            #expect(buffer.remove(from: .back) == 10)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `growth doubles capacity`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(2))
            )
            let originalCap = buffer.capacity

            var i = 0
            let needed = Int(originalCap.underlying.rawValue) + 1
            while i < needed {
                buffer.append(i * 10)
                i += 1
            }

            #expect(buffer.capacity.underlying.rawValue > originalCap.underlying.rawValue)

            i = 0
            while i < needed {
                #expect(buffer.remove(from: .front) == i * 10)
                i += 1
            }
        }

        @Test
        func `drain removes all in front-to-back order`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            var drained: [Int] = []
            buffer.drain { drained.append($0) }
            #expect(drained == [10, 20, 30])
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `removeAll clears buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                1, 2, 3,
            ])
            buffer.removeAll()
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `peek at the front and the back (Copyable)`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            #expect(buffer.peek(at: .front) == 10)
            #expect(buffer.peek(at: .back) == 30)
        }

        @Test
        func `Iterable iteration (Copyable)`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])

            var collected: [Int] = []
            buffer.forEach { collected.append($0) }
            #expect(collected == [10, 20, 30])
        }

        @Test
        func `single element`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .one
            )
            buffer.append(42)
            #expect(buffer.count == .one)
            #expect(buffer.remove(from: .back) == 42)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `reserve(minimum:) grows if needed`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(2))
            )
            buffer.reserve(minimum: .init(_unchecked: Cardinal(100)))
            #expect(buffer.capacity.underlying.rawValue >= 100)
        }

        @Test
        func `forEach visits all elements`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            var visited: [Int] = []
            buffer.forEach { visited.append($0) }
            #expect(visited == [10, 20, 30])
        }

        @Test
        func `subscript read and write`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            #expect(buffer[.init(_unchecked: Ordinal(0))] == 10)
            #expect(buffer[.init(_unchecked: Ordinal(1))] == 20)
            #expect(buffer[.init(_unchecked: Ordinal(2))] == 30)
            buffer[.init(_unchecked: Ordinal(1))] = 999
            #expect(buffer[.init(_unchecked: Ordinal(1))] == 999)
        }

        @Test
        func `swap exchanges two elements`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            let done = buffer.swap(at: .init(_unchecked: Ordinal(0)), with: .init(_unchecked: Ordinal(2)))
            #expect(done)
            #expect(buffer[.init(_unchecked: Ordinal(0))] == 30)
            #expect(buffer[.init(_unchecked: Ordinal(2))] == 10)
        }

        @Test
        func `truncate removes trailing elements`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30, 40, 50,
            ])
            buffer.truncate(to: .init(_unchecked: Cardinal(3)))
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
            #expect(buffer.peek(at: .back) == 30)
        }
    }

    extension `Buffer.Linear Tests`.`Edge Case` {

        @Test
        func `truncate to zero empties buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            buffer.truncate(to: .zero)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `swap same index is no-op`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            let done = buffer.swap(at: .init(_unchecked: Ordinal(1)), with: .init(_unchecked: Ordinal(1)))
            #expect(done)
            #expect(buffer[.init(_unchecked: Ordinal(1))] == 20)
        }

        @Test
        func `empty buffer properties`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            #expect(buffer.count == .zero)
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `initialize at an off-discipline slot traps instead of silently desyncing header count`()
                async
            {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                        minimumCapacity: .init(_unchecked: Cardinal(4))
                    )
                    buffer.append(1)

                    buffer.initialize(at: .init(_unchecked: Ordinal(3)), to: 99)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `move at an off-discipline slot traps instead of silently desyncing header count`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                        minimumCapacity: .init(_unchecked: Cardinal(4))
                    )
                    buffer.append(1)
                    buffer.append(2)
                    buffer.append(3)

                    _ = buffer.move(at: .init(_unchecked: Ordinal(0)))
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `move at the first slot of an empty buffer traps`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: 4)
                    _ = buffer.move(at: 0)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `an initialization that leaves out the first slot traps`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([1, 2])
                    buffer.initialization = .one(1..<2)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `an initialization past the capacity traps`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: 4)
                    buffer.initialization = .linear(count: buffer.capacity.add.saturating(.one))
                }
            }
        #endif

        @Test
        func `an initialization up to the capacity fills the buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: 4)
            buffer.initialization = .linear(count: buffer.capacity)
            #expect(buffer.count == buffer.capacity)
        }

        @Test
        func `an empty buffer gives no element at either end`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(minimumCapacity: 4)
            #expect(buffer.peek(at: .front) == nil)
            #expect(buffer.peek(at: .back) == nil)
            #expect(buffer.front == nil)
            #expect(buffer.back == nil)
            #expect(buffer.remove(from: .front) == nil)
            #expect(buffer.remove(from: .back) == nil)
            #expect(buffer.count == .zero)
        }
    }

    extension `Buffer.Linear Tests`.Integration {

        @Test
        func `drain then reuse`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                10, 20, 30,
            ])
            buffer.drain { _ in }
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            buffer.append(40)
            #expect(buffer.peek(at: .front) == 40)
        }
    }
#endif
