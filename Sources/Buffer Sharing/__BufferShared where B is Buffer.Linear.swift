#if Sharing
    public import Buffer
    public import Buffer_Linear
    public import Buffer_Storage
    public import Cardinal
    import Carrier
    import Index
    public import Memory
    import Memory_Small
    import Ordinal
    public import Ownership
    import Property
    public import Storage
    import Store
    public import Tagged

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            self.init(box: Ownership.Box(unchecked: buffer, strategy: _SharedLinear<Resource, Element>.self))
        }
    }

    extension __BufferShared where Element: Copyable, B: ~Copyable {

        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            self.init(box: Ownership.Box(buffer, strategy: _SharedLinear<Resource, Element>.self))
        }
    }

    extension __BufferShared where Element: Copyable, B: ~Copyable {

        @inlinable
        public var isUnique: Bool {
            mutating get { box.isUnique }
        }
    }

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public mutating func append<Resource: Memory.Growable & ~Copyable>(_ element: consuming Element)
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            unshare()
            unsafe box.unguarded.append(element)
        }

        @inlinable
        public mutating func remove<Resource: Memory.Growable & ~Copyable>(
            from position: Buffer<B>.Position
        )
            -> Element?
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            unshare()
            return unsafe box.unguarded.remove(from: position)
        }

        @inlinable
        public mutating func reserve<Resource: Memory.Growable & ~Copyable>(
            minimum minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        )
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            unsafe box.unguarded.reserve(minimum: minimumCapacity)
        }

        @inlinable
        public mutating func reserve<Resource: Memory.Growable & ~Copyable>(minimum minimumCapacity: Tagged<Element, Cardinal>)
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        public mutating func reallocate<Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        )
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            unsafe box.unguarded.reallocate(capacity: newCapacity)
        }

        @inlinable
        public mutating func reallocate<Resource: Memory.Growable & ~Copyable>(capacity newCapacity: Tagged<Element, Cardinal>)
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            reallocate(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity(stopping: newCapacity))
        }
    }

    @usableFromInline
    internal enum _SharedLinear<Resource: Memory.Growable & SendableMetatype & ~Copyable, Element: ~Copyable> {}

    extension _SharedLinear: Ownership.Drain where Resource: ~Copyable, Element: ~Copyable {

        @usableFromInline
        internal typealias Value = Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear

        @usableFromInline
        internal static func drain(_ value: inout Value) {}
    }

    extension _SharedLinear: Ownership.Clone where Resource: ~Copyable {

        @usableFromInline
        internal static func clone(_ value: borrowing Value) -> Value {
            value.clone(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity(clamping: value.capacity))
        }
    }
#endif
