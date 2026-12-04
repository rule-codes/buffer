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
            for (i, element) in elements.enumerated() {
                let slot = Index::Index<Bit::Bit>(Ordinal(UInt(i)))
                buffer.insert(element, at: slot)
            }
            self = buffer
        }
    }

    extension Buffer.Slab.Inline: Iterable where S: ~Copyable, S.Element: Copyable {

        public borrowing func makeIterator() -> [S.Element].Iterator {
            _occupiedElements().makeIterator()
        }

        @_implements(Iterable,Iterator)
        public typealias IterableIterator = Iterator::Iterator.Materializing<
            Iterator::Iterator.Standard<[S.Element].Iterator>
        >

        @_implements(Iterable,makeIterator())
        public borrowing func iterableMakeIterator() -> IterableIterator {
            IterableIterator(Iterator::Iterator.Standard(_occupiedElements().makeIterator()))
        }
    }

    @available(*, deprecated, renamed: "Iterator.Materializing")
    public typealias BufferSlabMaterializingIterator<
        Source: Iterator::Iterator.`Protocol` & ~Copyable & ~Escapable
    > = Iterator::Iterator.Materializing<Source>
    where Source.Element: Copyable & Escapable
#endif
