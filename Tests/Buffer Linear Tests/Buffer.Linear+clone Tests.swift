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
        struct Cloning {

            @Test
            func `clone produces independent storage`() {
                var original = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                    1, 2, 3,
                ])
                let cloned = original.clone()

                original.append(999)

                #expect(original.count == .init(_unchecked: Cardinal(4)))
                #expect(cloned.count == .init(_unchecked: Cardinal(3)))
            }

            @Test
            func `clone sizes capacity to count`() {
                var source = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                    minimumCapacity: .init(clamping: .zero)
                )
                source.reserve(minimum: .init(clamping: 100))
                source.append(1)
                source.append(2)

                let cloned = source.clone()

                #expect(cloned.count == .init(_unchecked: Cardinal(2)))
                #expect(cloned.capacity >= .init(_unchecked: Cardinal(2)))

                #expect(cloned.capacity < source.capacity)
            }

            @Test
            func `clone of empty buffer`() {
                let source = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear(
                    minimumCapacity: .init(clamping: .zero)
                )
                let cloned = source.clone()
                let clonedIsEmpty = cloned.isEmpty
                #expect(clonedIsEmpty)
            }

            @Test
            func `clone with explicit capacity`() {
                var source = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear([
                    10, 20, 30,
                ])
                let cloned = source.clone(capacity: .init(clamping: 50))

                #expect(cloned.count == .init(_unchecked: Cardinal(3)))
                #expect(cloned.capacity >= .init(_unchecked: Cardinal(50)))

                source.append(999)
                #expect(cloned.count == .init(_unchecked: Cardinal(3)))
            }
        }
    }
#endif
