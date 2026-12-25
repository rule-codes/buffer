#if Ring
    public import Buffer_Ring

    extension Buffer.Ring where S: Store.`Protocol`, S: ~Copyable {

        @inlinable
        public init<E>(
            _ elements: [E],
            minimumCapacity: UInt = 0
        ) where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            let cap: Tagged<E, Cardinal> = .init(
                _unchecked: Cardinal(Swift::max(UInt(elements.count), minimumCapacity))
            )
            var buffer = Self(minimumCapacity: cap)
            for element in elements {
                buffer.push(element, to: .back)
            }
            self = buffer
        }
    }
#endif
