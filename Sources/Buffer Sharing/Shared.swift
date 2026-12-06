#if Sharing
    public import Buffer
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Ordinal
    public import Ownership
    import Property
    public import Store
    import Tagged

    extension Buffer where S: Store.`Protocol` & Buffer.`Protocol` & ~Copyable {

        public typealias Shared = __BufferShared<S.Element, S>
    }

    @frozen
    public struct __BufferShared<
        Value: ~Copyable,
        B: Store.`Protocol` & Buffer.`Protocol` & ~Copyable
    >: ~Copyable where B.Element == Value {

        @usableFromInline
        internal var box: Ownership.Box<B>

        /// Shares the buffer a box holds; the box decides how the buffer is drained and cloned.
        @inlinable
        public init(box: consuming Ownership.Box<B>) {
            self.box = box
        }
    }

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {
        @usableFromInline
        package var _boxID: ObjectIdentifier { box.identity }
    }

    extension __BufferShared: Copyable where Element: Copyable, B: ~Copyable {}

    extension __BufferShared: Sendable where Element: ~Copyable, B: Sendable & ~Copyable {}

    extension __BufferShared where Value: ~Copyable, B: ~Copyable {

        // WHY: declared in the type, not in a conditional extension or inferred by a conformance:
        // debug info built with assertions (Windows) stopped on those.
        // TRACKING: rule-codes/toolchain-issues#9
        public typealias Element = Value
    }
#endif
