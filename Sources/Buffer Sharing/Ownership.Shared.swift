#if Sharing
    import Affine
    public import Buffer
    public import Buffer_Linear
    import Cardinal
    import Carrier
    import Index
    public import Memory
    public import Memory_Allocator
    import Memory_Allocator_Protocol
    import Ordinal
    public import Ownership
    import Property
    public import Standard_Library_Extensions_Span
    public import Storage
    import Store
    import Tagged

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public func withSpan<Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
            _ body: (Swift::Span<Element>) throws(Failure) -> R
        ) throws(Failure) -> R
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            try unsafe Self._withSpan(box.unguarded, body)
        }

        @inlinable
        public mutating func withMutableSpan<Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
            _ body: (inout Span<Element>.Mutable) throws(Failure) -> R
        ) throws(Failure) -> R
        where
            B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            Element: Copyable
        {
            unshare()
            return try unsafe Self._withMutableSpan(&box.unguarded, body)
        }

        @inlinable
        public mutating func withMutableSpan<Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
            assumingUnique body: (inout Span<Element>.Mutable) throws(Failure) -> R
        ) throws(Failure) -> R
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            assert(box.isUnique, "AssumingUnique on a shared box")
            return try unsafe Self._withMutableSpan(&box.unguarded, body)
        }

        @available(*, deprecated, message: "rewrite: withMutableSpan(assumingUnique: $0)")
        @inlinable
        public mutating func withMutableSpanAssumingUnique<Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
            _ body: (inout Span<Element>.Mutable) throws(Failure) -> R
        ) throws(Failure) -> R
        where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear {
            try withMutableSpan(assumingUnique: body)
        }

        @inlinable
        package static func _withSpan<Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
            _ buffer:
                borrowing Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            _ body: (Swift::Span<Element>) throws(Failure) -> R
        ) throws(Failure) -> R {
            try body(buffer.span)
        }

        @inlinable
        package static func _withMutableSpan<Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
            _ buffer: inout Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear,
            _ body: (inout Span<Element>.Mutable) throws(Failure) -> R
        ) throws(Failure) -> R {
            var span = buffer.mutableSpan()
            return try body(&span)
        }
    }

    extension __BufferShared: Equatable where Element: Equatable, B: ~Copyable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            guard lhs.count == rhs.count else { return false }
            var slot: Index<Element> = .zero
            let end = lhs.count.map(Ordinal.init)
            while slot < end {
                guard lhs[slot] == rhs[slot] else { return false }
                slot += .one
            }
            return true
        }
    }

    extension __BufferShared: Hashable where Element: Hashable, B: ~Copyable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            hasher.combine(Int(bitPattern: count.underlying))
            var slot: Index<Element> = .zero
            let end = count.map(Ordinal.init)
            while slot < end {
                hasher.combine(self[slot])
                slot += .one
            }
        }
    }

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public mutating func modify<R: ~Copyable, Failure: Swift::Error>(
            _ body: (inout B) throws(Failure) -> R
        ) throws(Failure) -> R {
            unshare()
            return try unsafe body(&box.unguarded)
        }

        @available(*, deprecated, renamed: "modify(_:)")
        @inlinable
        public mutating func withUnique<R: ~Copyable, Failure: Swift::Error>(
            _ body: (inout B) throws(Failure) -> R
        ) throws(Failure) -> R {
            try modify(body)
        }

        @inlinable
        public mutating func modify<T: ~Copyable, R: ~Copyable, Failure: Swift::Error>(
            consuming payload: consuming T,
            _ body: (inout B, consuming T) throws(Failure) -> R
        ) throws(Failure) -> R {
            unshare()
            return try unsafe body(&box.unguarded, payload)
        }

        @available(*, deprecated, renamed: "modify(consuming:_:)")
        @inlinable
        public mutating func withUnique<T: ~Copyable, R: ~Copyable, Failure: Swift::Error>(
            consuming payload: consuming T,
            _ body: (inout B, consuming T) throws(Failure) -> R
        ) throws(Failure) -> R {
            try modify(consuming: payload, body)
        }

        @inlinable
        public func read<R: ~Copyable, Failure: Swift::Error>(
            _ body: (borrowing B) throws(Failure) -> R
        ) throws(Failure) -> R {
            try unsafe body(box.unguarded)
        }

        @available(*, deprecated, renamed: "read(_:)")
        @inlinable
        public func withColumn<R: ~Copyable, Failure: Swift::Error>(
            _ body: (borrowing B) throws(Failure) -> R
        ) throws(Failure) -> R {
            try read(body)
        }
    }
#endif
