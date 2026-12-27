#if Sharing
    public import Buffer
    public import Buffer_Linear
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
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
                .Bounded
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded {
            self.init(box: Ownership.Box(unchecked: buffer, strategy: _SharedLinearBounded<Resource, Element>.self))
        }
    }

    extension __BufferShared where Element: Copyable, B: ~Copyable {

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
                .Bounded
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded {
            self.init(box: Ownership.Box(buffer, strategy: _SharedLinearBounded<Resource, Element>.self))
        }
    }

    @usableFromInline
    internal enum _SharedLinearBounded<Resource: Memory.Growable & SendableMetatype & ~Copyable, Element: ~Copyable> {}

    extension _SharedLinearBounded: Ownership.Drain where Resource: ~Copyable, Element: ~Copyable {

        @usableFromInline
        internal typealias Value = Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded

        @usableFromInline
        internal static func drain(_ value: inout Value) {
            value.removeAll()
        }
    }

    extension _SharedLinearBounded: Ownership.Clone where Resource: ~Copyable {

        @usableFromInline
        internal static func clone(_ value: borrowing Value) -> Value {
            value.clone()
        }
    }
#endif
