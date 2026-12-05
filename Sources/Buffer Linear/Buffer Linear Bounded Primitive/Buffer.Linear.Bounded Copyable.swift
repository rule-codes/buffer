#if Linear
    import Cardinal
    import Index
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    import Span
    public import Storage
    import Store
    import Tagged

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public init<E, Resource: Memory.Growable & ~Copyable>(_ elements: [E], capacity: UInt) throws(Self.Error)
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            guard elements.count <= Int(capacity) else { throw .capacityExceeded }
            var buffer = Self(minimumCapacity: .init(capacity))
            for element in elements {
                _ = buffer.append(element)
            }
            self = buffer
        }
    }
#endif
