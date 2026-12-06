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
        struct Reallocation {

            @Test
            func `reallocate can grow`() {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                    1, 2, 3,
                ])
                let initial = buffer.capacity
                buffer.reallocate(capacity: .init(_unchecked: Cardinal(100)))
                #expect(buffer.capacity >= .init(_unchecked: Cardinal(100)))
                #expect(buffer.capacity > initial)
                #expect(buffer.count == .init(_unchecked: Cardinal(3)))
            }

            @Test
            func `reallocate can shrink`() {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                    minimumCapacity: .zero
                )
                buffer.reserve(minimum: .init(_unchecked: Cardinal(100)))
                buffer.append(1)
                buffer.append(2)
                let beforeShrink = buffer.capacity
                buffer.reallocate(capacity: .init(_unchecked: Cardinal(5)))
                #expect(buffer.count == .init(_unchecked: Cardinal(2)))
                #expect(buffer.capacity < beforeShrink)
                #expect(buffer.capacity >= .init(_unchecked: Cardinal(2)))
            }

            @Test
            func `reallocate preserves existing elements on grow`() {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                    10, 20, 30,
                ])
                buffer.reallocate(capacity: .init(_unchecked: Cardinal(50)))
                #expect(buffer.count == .init(_unchecked: Cardinal(3)))

                #expect(buffer.span.count == 3)
            }

            @Test
            func `reallocate preserves existing elements on shrink`() {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                    minimumCapacity: .zero
                )
                buffer.reserve(minimum: .init(_unchecked: Cardinal(100)))
                buffer.append(42)
                buffer.append(43)
                buffer.reallocate(capacity: .init(_unchecked: Cardinal(2)))
                #expect(buffer.count == .init(_unchecked: Cardinal(2)))
                #expect(buffer.span.count == 2)
            }

            @Test
            func `reallocate to capacity equal to count`() {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                    1, 2, 3,
                ])
                buffer.reserve(minimum: .init(_unchecked: Cardinal(100)))
                buffer.reallocate(capacity: .init(_unchecked: Cardinal(3)))
                #expect(buffer.count == .init(_unchecked: Cardinal(3)))
                #expect(buffer.capacity >= .init(_unchecked: Cardinal(3)))
            }
        }
    }
#endif
