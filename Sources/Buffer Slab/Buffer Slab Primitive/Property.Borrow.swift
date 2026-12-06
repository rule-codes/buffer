#if Slab
    import Affine
    public import Bit_Vector
    import Growth
    public import Index
    public import Memory
    public import Memory_Small
    import Ordinal
    public import Storage

    extension Property.Borrow where Base: ~Copyable {

        @inlinable
        public func occupied<Element>(
            _ body: (Index::Index<Bit::Bit>) -> Void
        )
        where
            Tag == Sequence.ForEach,
            Base == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Slab
        {
            base.value.header.bitmap.ones.forEach(body)
        }

        @inlinable
        public func occupied<Element>(
            _ body: (Index::Index<Bit::Bit>) -> Void
        )
        where
            Tag == Sequence.ForEach,
            Base == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Slab.Bounded
        {
            base.value.header.bitmap.ones.forEach(body)
        }
    }
#endif
