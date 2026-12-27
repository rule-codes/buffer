#if Slab
    import Affine
    public import Index
    public import Iterator
    import Ordinal

    extension Buffer.Slab.Inline where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public init(_ elements: [S.Element]) throws(Self.Error) {
            guard elements.count <= wordCount else { throw .capacityExceeded }
            var buffer = Self()
            for (position, element) in elements.enumerated() {
                try buffer.insert(element, at: Index::Index<Bit::Bit>(Ordinal(UInt(position))))
            }
            self = buffer
        }
    }

    extension Buffer.Slab.Inline: Iterable where S: ~Copyable, S.Element: Copyable {

        public borrowing func makeIterator() -> [S.Element].Iterator {
            elements().makeIterator()
        }

        @_implements(Iterable,Iterator)
        public typealias IterableIterator = Iterator::Iterator.Materializing<
            Iterator::Iterator.Standard<[S.Element].Iterator>
        >

        @_implements(Iterable,makeIterator())
        @_lifetime(immortal)
        public borrowing func iterableMakeIterator() -> IterableIterator {
            IterableIterator(Iterator::Iterator.Standard(elements().makeIterator()))
        }
    }
#endif
