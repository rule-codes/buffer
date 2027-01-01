#if Ring
    public import Buffer_Ring

    extension Buffer.Ring where S: Store.`Protocol`, S: ~Copyable {

        @inlinable
        public init<E>(_ elements: [E])
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            var buffer = Self(minimumCapacity: .init(clamping: .init(UInt(elements.count))))
            for element in elements {
                buffer.push(element, to: .back)
            }
            self = buffer
        }
    }
#endif
