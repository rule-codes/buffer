#if Linear
    public import Buffer_Linear

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public init<E>(_ elements: [E], minimumCapacity: UInt = 0)
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            let cap: Tagged<E, Cardinal> = .init(Swift::max(UInt(elements.count), minimumCapacity))
            var buffer = Self(minimumCapacity: cap)
            for element in elements {
                buffer.append(element)
            }
            self = buffer
        }
    }
#endif
