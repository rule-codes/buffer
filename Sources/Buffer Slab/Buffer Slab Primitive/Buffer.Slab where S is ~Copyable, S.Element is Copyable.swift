#if Slab
    public import Bit_Vector
    public import Index
    import Ordinal

    extension Buffer.Slab where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public func peek(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            guard isOccupied(at: slot) else { return nil }
            return storage[slot.retag(S.Element.self)]
        }
    }
#endif
