#if Ring
    public import Cardinal
    import Carrier
    import Cyclic
    import Difference
    import Index
    import Iterator
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Storage
    import Store
    public import Tagged

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<Element, Resource: Memory.Growable & ~Copyable>(
            _ elements: [Element],
            capacity: UInt
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard elements.count <= Int(capacity) else { throw .capacityExceeded }
            var buffer = Self(
                minimumCapacity: Tagged<Element, Cardinal>(_unchecked: Cardinal(capacity))
            )
            for element in elements {
                _ = buffer._pushBack(element)
            }
            self = buffer
        }
    }
#endif
