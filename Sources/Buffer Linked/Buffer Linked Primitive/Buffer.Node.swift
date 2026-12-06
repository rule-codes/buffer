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

#endif
