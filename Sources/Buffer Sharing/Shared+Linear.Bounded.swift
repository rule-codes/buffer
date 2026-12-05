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
            self.init(box: Ownership.Box(buffer, drain: { $0.remove.all() }))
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
            self.init(
                box: Ownership.Box(
                    buffer,
                    drain: { $0.remove.all() },
                    clone: { $0.clone() }
                )
            )
        }
    }
#endif
