#if Slab
    import Affine
    import Index
    import Ordinal

    extension Buffer.Slab where S: ~Copyable {

        @frozen
        public struct Inline<let wordCount: Int>: ~Copyable {

            @usableFromInline
            internal var slots: InlineArray<wordCount, S.Element?>

            @inlinable
            public init() {
                self.slots = InlineArray { _ in nil }
            }
        }
    }

    extension Buffer.Slab.Inline: Sendable where S: ~Copyable, S.Element: Sendable & ~Copyable {}

    extension Buffer.Slab.Inline where S: ~Copyable {

        public typealias Error = Buffer.Slab.Error
    }
#endif
