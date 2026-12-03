#if Shared
    public import Buffer
    import Cardinal
    import Carrier
    import Index
    import Memory_Allocator_Protocol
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
        Element: ~Copyable,
        B: Store.`Protocol` & Buffer.`Protocol` & ~Copyable
    >: ~Copyable where B.Element == Element {

        @usableFromInline
        internal var box: Ownership.Box<B>

        @usableFromInline
        internal init(box: consuming Ownership.Box<B>) {
            self.box = box
        }
    }

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {
        @usableFromInline
        package var _boxID: ObjectIdentifier { box.identity }
    }

    extension __BufferShared: Copyable where Element: Copyable, B: ~Copyable {}

    extension __BufferShared: Sendable where Element: ~Copyable, B: Sendable & ~Copyable {}
#endif
