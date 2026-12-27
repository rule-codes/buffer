#if Sharing
    public import Buffer_Storage
    import Buffer
    public import Cardinal
    import Carrier
    import Index
    public import Memory
    import Memory_Small
    import Ordinal
    public import Ownership
    import Property
    public import Storage
    public import Store
    public import Tagged

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public init(
            _ store: consuming Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>
        )
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            self.init(box: Ownership.Box(unchecked: store, strategy: _SharedGenerational<Element>.self))
        }
    }

    extension __BufferShared where Element: Copyable, B: ~Copyable {

        @inlinable
        public init(
            _ store: consuming Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>
        )
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            self.init(box: Ownership.Box(store, strategy: _SharedGenerational<Element>.self))
        }
    }

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public mutating func insert(_ element: consuming Element) -> Store.Generational.Handle
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            unshare()
            return unsafe box.unguarded.insert(element)
        }

        @inlinable
        public mutating func remove(_ handle: Store.Generational.Handle) -> Element?
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            unshare()
            return unsafe box.unguarded.remove(handle)
        }

        @inlinable
        public subscript(_ handle: Store.Generational.Handle) -> Element
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            _read { yield unsafe box.unguarded[handle] }
            _modify {
                unshare()
                yield unsafe &box.unguarded[handle]
            }
        }

        @inlinable
        public func contains(_ handle: Store.Generational.Handle) -> Bool
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            unsafe box.unguarded.contains(handle)
        }

        @inlinable
        public mutating func grow(to slotCapacity: Tagged<Element, Cardinal>)
        where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {
            unshare()
            unsafe box.unguarded.grow(to: slotCapacity)
        }
    }

    @usableFromInline
    internal enum _SharedGenerational<Element: ~Copyable> {}

    extension _SharedGenerational: Ownership.Drain where Element: ~Copyable {

        @usableFromInline
        internal typealias Value = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>

        @usableFromInline
        internal static func drain(_ value: inout Value) {
            value.removeAll()
        }
    }

    extension _SharedGenerational: Ownership.Clone {

        @usableFromInline
        internal static func clone(_ value: borrowing Value) -> Value {
            value.clone()
        }
    }
#endif
