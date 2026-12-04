#if Slab
    import Affine
    import Bit_Vector_Static
    public import Growth
    public import Index
    import Ordinal

    extension Buffer.Slab.Header where S: ~Copyable {

        @usableFromInline
        struct Static<let wordCount: Int>: Copyable, Sendable {

            @usableFromInline
            var bitmap: Bit.Vector.Static<wordCount>

            @inlinable
            init() {
                self.bitmap = .init()
            }
        }
    }

    extension Buffer.Slab.Header.Static where S: ~Copyable {

        @inlinable
        var occupancy: Tagged<Bit, Cardinal> {
            bitmap.popcount
        }

        @inlinable
        var isEmpty: Bool {
            bitmap.isEmpty
        }

        @inlinable
        var isFull: Bool {
            bitmap.isFull
        }

        @inlinable
        func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            bitmap[slot]
        }

        @inlinable
        func vacancy(max: Tagged<Bit, Cardinal>) -> Index::Index<Bit::Bit>? {
            bitmap.zeros.first(max: max)
        }
    }
#endif
