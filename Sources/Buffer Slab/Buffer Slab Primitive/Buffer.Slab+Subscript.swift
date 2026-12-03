#if Slab
    import Affine
    public import Bit_Vector_Bounded
    import Growth
    public import Index
    import Ordinal
    import Storage

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public var capacity: Tagged<Bit, Cardinal> {
            header.bitmap.capacity.maximum
        }
    }

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public subscript(slot: Index::Index<Bit::Bit>) -> S.Element {
            _read {
                precondition(header.bitmap[slot], "read at a vacant slot")
                yield storage[slot.retag(S.Element.self)]
            }
        }
    }

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public var forEach: Property<Sequence.ForEach, Self>.Borrow {
            _read {
                yield Property<Sequence.ForEach, Self>.Borrow(self)
            }
        }
    }
#endif
