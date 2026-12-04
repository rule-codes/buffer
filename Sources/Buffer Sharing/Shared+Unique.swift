#if Sharing
    public import Buffer
    public import Buffer_Linear
    public import Cardinal
    import Carrier
    import Index
    public import Memory
    public import Memory_Allocator
    public import Memory_Allocator_Protocol
    import Memory_Small
    import Ordinal
    public import Ownership
    import Property
    public import Storage
    import Store
    public import Tagged

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        /// Shares a linear buffer.
        ///
        /// The box drains nothing before it destroys the buffer: its storage destroys its own elements, as it does
        /// for a buffer that was never shared, so emptying the buffer first would do that work twice over.
        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            self.init(box: Ownership.Box(buffer, drain: { _ in }))
        }
    }

    extension __BufferShared where Element: Copyable, B: ~Copyable {

        /// Shares a linear buffer whose copies detach on write.
        ///
        /// The box drains nothing before it destroys the buffer, for the reason given on the initializer above.
        @inlinable
        public init<Resource: Memory.Growable & SendableMetatype & ~Copyable>(
            _ buffer:
                consuming Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        )
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            self.init(
                box: Ownership.Box(
                    buffer,
                    drain: { _ in },
                    clone: { $0.clone() }
                )
            )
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
        static func _write(_ column: inout B) {}
    }

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public mutating func append<Resource: Memory.Growable & ~Copyable>(_ element: consuming Element)
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            unsafe box.unguarded.append(element)
        }

        @inlinable
        public mutating func append<Resource: Memory.Growable & ~Copyable>(assumingUnique element: consuming Element)
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            assert(box.isUnique, "AssumingUnique on a shared box")
            unsafe box.unguarded.append(element)
        }

        @available(*, deprecated, renamed: "append(assumingUnique:)")
        @inlinable
        public mutating func appendAssumingUnique<Resource: Memory.Growable & ~Copyable>(_ element: consuming Element)
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            append(assumingUnique: element)
        }

        @inlinable
        public mutating func remove<Resource: Memory.Growable & ~Copyable>(
            from position: Buffer<B>.Position
        )
            -> Element
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            return unsafe box.unguarded.remove(from: position)
        }

        @available(*, deprecated, message: "rewrite: remove(from: .back)")
        @inlinable
        public mutating func removeLast<Resource: Memory.Growable & ~Copyable>()
            -> Element
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            remove(from: .back)
        }

        @inlinable
        public mutating func remove<Resource: Memory.Growable & ~Copyable>(
            assumingUnique position: Buffer<B>.Position
        )
            -> Element
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            assert(box.isUnique, "AssumingUnique on a shared box")
            return unsafe box.unguarded.remove(from: position)
        }

        @available(*, deprecated, message: "rewrite: remove(assumingUnique: .back)")
        @inlinable
        public mutating func removeLastAssumingUnique<Resource: Memory.Growable & ~Copyable>()
            -> Element
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            remove(assumingUnique: .back)
        }

        @inlinable
        public mutating func reserve<Resource: Memory.Growable & ~Copyable>(minimum minimumCapacity: Tagged<Element, Cardinal>)
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            unsafe box.unguarded.reserve(minimum: minimumCapacity)
        }

        @available(*, deprecated, renamed: "reserve(minimum:)")
        @inlinable
        public mutating func reserveCapacity<Resource: Memory.Growable & ~Copyable>(_ minimumCapacity: Tagged<Element, Cardinal>)
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            reserve(minimum: minimumCapacity)
        }

        @inlinable
        public mutating func reallocate<Resource: Memory.Growable & ~Copyable>(capacity newCapacity: Tagged<Element, Cardinal>)
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            unsafe box.unguarded.reallocate(capacity: newCapacity)
        }
    }
#endif
