#if Sharing
    import Buffer
    public import Buffer_Ring
    public import Memory
    public import Ownership
    public import Storage

    @usableFromInline
    internal enum _SharedRingBounded<Resource: Memory.Growable & SendableMetatype & ~Copyable, Element: ~Copyable> {}

    extension _SharedRingBounded: Ownership.Drain where Resource: ~Copyable, Element: ~Copyable {

        @usableFromInline
        internal typealias Value = Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring.Bounded

        @usableFromInline
        internal static func drain(_ value: inout Value) {
            value.removeAll()
        }
    }

    extension _SharedRingBounded: Ownership.Clone where Resource: ~Copyable {

        @usableFromInline
        internal static func clone(_ value: borrowing Value) -> Value {
            value.clone()
        }
    }
#endif
