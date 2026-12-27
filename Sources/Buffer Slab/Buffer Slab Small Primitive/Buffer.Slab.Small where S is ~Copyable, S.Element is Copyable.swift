#if Slab
    import Affine
    public import Index
    import Ordinal

    extension Buffer.Slab.Small where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public func peek(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            switch heap {
            case .some(let slab): return slab.peek(at: slot)
            case .none: return inline.peek(at: slot)
            }
        }
    }
#endif
