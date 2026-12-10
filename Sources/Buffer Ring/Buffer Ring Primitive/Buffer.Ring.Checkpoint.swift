#if Ring
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    import Iterator
    import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Store
    public import Tagged

    extension Buffer.Ring where S: ~Copyable {

        @frozen public struct Checkpoint: Copyable, Sendable {
            @usableFromInline
            package let head: Index<S.Element>

            @usableFromInline
            package let count: Tagged<S.Element, Cardinal>

            @usableFromInline
            package let capacity: Tagged<S.Element, Cardinal>

            @inlinable
            package init(
                head: Index<S.Element>,
                count: Tagged<S.Element, Cardinal>,
                capacity: Tagged<S.Element, Cardinal>
            ) {
                self.head = head
                self.count = count
                self.capacity = capacity
            }
        }
    }

    extension Buffer.Ring.Checkpoint: Comparable where S: ~Copyable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.count == rhs.count
        }

        @inlinable
        public static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.count > rhs.count
        }
    }
#endif
