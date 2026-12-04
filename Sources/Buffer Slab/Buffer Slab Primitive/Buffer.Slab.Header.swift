#if Slab
    import Affine
    public import Bit_Vector_Bounded
    import Growth
    public import Index
    import Ordinal

    extension Buffer.Slab where S: ~Copyable {

        public struct Header {

            public var bitmap: Bit.Vector.Bounded

            @inlinable
            public init(capacity: Tagged<Bit, Cardinal>) {
                do throws(Bit.Vector.Bounded.Error) {
                    self.bitmap = try Bit.Vector.Bounded(capacity: capacity, count: capacity)
                } catch {
                    preconditionFailure(
                        "Bit.Vector.Bounded(capacity:count:) cannot overflow when count == capacity: \(error)"
                    )
                }
            }
        }
    }

    extension Buffer.Slab.Header where S: ~Copyable {

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> {
            bitmap.popcount
        }

        @inlinable
        public var isEmpty: Bool {
            bitmap.popcount == .zero
        }

        @inlinable
        public var isFull: Bool {
            bitmap.popcount >= bitmap.capacity.maximum
        }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            bitmap[slot]
        }

        @inlinable
        public func vacancy(maximum: Tagged<Bit, Cardinal>) -> Index::Index<Bit::Bit>? {
            bitmap.zeros.first(max: maximum)
        }

        @available(*, deprecated, renamed: "vacancy(maximum:)")
        @inlinable
        public func firstVacant(max: Tagged<Bit, Cardinal>) -> Index::Index<Bit::Bit>? {
            vacancy(maximum: max)
        }
    }
#endif
