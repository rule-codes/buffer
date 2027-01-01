#if Linear
    public import Buffer_Linear

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public init<E>(_ elements: [E])
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            var buffer = Self(minimumCapacity: .init(clamping: .init(UInt(elements.count))))
            for element in elements {
                buffer.append(element)
            }
            self = buffer
        }
    }
#endif
