#if Sharing
    public import Buffer
    public import Buffer_Ring
    import Cardinal
    import Carrier
    import Index
    public import Memory
    import Memory_Small
    import Ordinal
    public import Ownership
    import Property
    public import Storage
    import Store
    import Tagged

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer: consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring {
            self.init(box: Ownership.Box(unchecked: buffer, strategy: _SharedRing<Resource, Element>.self))
        }

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring
                .Bounded
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring.Bounded {
            self.init(box: Ownership.Box(unchecked: buffer, strategy: _SharedRingBounded<Resource, Element>.self))
        }
    }

    extension __BufferShared where Element: Copyable, B: ~Copyable {

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer: consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring {
            self.init(box: Ownership.Box(buffer, strategy: _SharedRing<Resource, Element>.self))
        }

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring
                .Bounded
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring.Bounded {
            self.init(box: Ownership.Box(buffer, strategy: _SharedRingBounded<Resource, Element>.self))
        }
    }

    @usableFromInline
    internal enum _SharedRing<Resource: Memory.Growable & SendableMetatype & ~Copyable, Element: ~Copyable> {}

    extension _SharedRing: Ownership.Drain where Resource: ~Copyable, Element: ~Copyable {

        @usableFromInline
        internal typealias Value = Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring

        @usableFromInline
        internal static func drain(_ value: inout Value) {
            value.removeAll()
        }
    }

    extension _SharedRing: Ownership.Clone where Resource: ~Copyable {

        @usableFromInline
        internal static func clone(_ value: borrowing Value) -> Value {
            value.clone()
        }
    }
#endif
