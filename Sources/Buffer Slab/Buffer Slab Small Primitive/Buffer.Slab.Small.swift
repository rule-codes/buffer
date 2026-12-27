#if Slab
    extension Buffer.Slab where S: ~Copyable {

        @frozen
        public struct Small<let inlineCapacity: Int>: ~Copyable {

            @usableFromInline
            internal var inline: Buffer.Slab.Inline<inlineCapacity>

            @usableFromInline
            internal var heap: Buffer.Slab?

            @inlinable
            public init() {
                self.inline = Buffer.Slab.Inline()
                self.heap = nil
            }
        }
    }

    extension Buffer.Slab.Small: Sendable where S: Sendable & ~Copyable, S.Element: Sendable & ~Copyable {}

    extension Buffer.Slab.Small where S: ~Copyable {

        public typealias Error = Buffer.Slab.Error
    }
#endif
