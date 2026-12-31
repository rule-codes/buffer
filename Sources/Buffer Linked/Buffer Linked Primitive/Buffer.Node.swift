#if Linked
    internal import Storage
    public import Store

    extension Buffer where S: ~Copyable {

        @frozen
        public struct Node<let N: Int>: ~Copyable {

            public var element: S

            public var links: InlineArray<N, Store.Generational.Handle?>

            @inlinable
            public init(element: consuming S, links: InlineArray<N, Store.Generational.Handle?>) {
                self.element = element
                self.links = links
            }
        }
    }

    extension Buffer.Node: Copyable where S: Copyable {}

    extension Buffer.Node: Swift.Sendable where S: Swift.Sendable {}

    extension Buffer.Node where S: ~Copyable {

        @inlinable
        var next: Store.Generational.Handle? {
            get { links.count > 0 ? links[0] : nil }
            set { if links.count > 0 { links[0] = newValue } }
        }

        @inlinable
        var previous: Store.Generational.Handle? {
            get { links.count > 1 ? links[1] : nil }
            set { if links.count > 1 { links[1] = newValue } }
        }
    }

#endif
