#if Linear
    public import Cardinal
    import Index
    public import Memory
    public import Memory_Allocator
    public import Memory_Allocator_Protocol
    public import Memory_Small
    public import Ordinal
    public import Ownership
    public import Property
    import Span
    public import Storage
    import Store
    public import Tagged

    extension Property.Borrow.Typed
    where
        Tag == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Linear.Peek,
        Base == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Linear.Bounded,
        Element: Copyable
    {

        @inlinable
        public var front: Element {
            precondition(base.value.header.count > .zero, "Cannot peek the front of an empty buffer")
            return base.value.storage[.zero]
        }

        @inlinable
        public var back: Element {
            precondition(base.value.header.count > .zero, "Cannot peek the back of an empty buffer")
            return base.value.storage[
                base.value.header.count.subtract.saturating(.one).map { Ordinal($0.rawValue) }
            ]
        }
    }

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

    extension Property.Borrow.Typed
    where
        Tag == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Element>>.Linear.Peek,
        Base == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Element>>.Linear.Bounded,
        Element: Copyable
    {

        @inlinable
        public var front: Element {
            precondition(base.value.header.count > .zero, "Cannot peek the front of an empty buffer")
            return base.value.storage[.zero]
        }

        @inlinable
        public var back: Element {
            precondition(base.value.header.count > .zero, "Cannot peek the back of an empty buffer")
            return base.value.storage[
                base.value.header.count.subtract.saturating(.one).map { Ordinal($0.rawValue) }
            ]
        }
    }
#endif
