#if Linear
    public import Cardinal
    public import Index
    public import Ordinal
    import Ownership
    import Span
    import Storage
    public import Store
    public import Tagged

    extension __StoreProtocol where Self: ~Copyable {

        @inlinable
        static func linearAppend(
            _ element: consuming Element,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            let slot = count.map(Ordinal.init)
            storage.initialize(at: slot, to: consume element)
            count = count.add.saturating(.one)
        }

        @inlinable
        static func linearRemoveFirst(
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Element {
            precondition(count > .zero, "Cannot remove the first element of an empty buffer")
            let element = storage.move(at: .zero)
            if count > .one {
                let secondSlot = Tagged<Element, Cardinal>.one.map(Ordinal.init)
                let followingCount = count.subtract.saturating(.one)
                storage.moveInitialize(from: secondSlot, to: .zero, count: followingCount)
            }
            count = count.subtract.saturating(.one)
            return element
        }

        @inlinable
        static func linearRemove(
            at index: Index<Element>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Element {
            precondition(index < Index<Element>(_unchecked: Ordinal(count.underlying)), "Index out of bounds")
            let element = storage.move(at: index)
            let nextSlot = (index + .one)
            let followingCount = count.subtract.saturating(
                Tagged<Element, Cardinal>(_unchecked: Cardinal(nextSlot.ordinal))
            )
            if followingCount > .zero {
                storage.moveInitialize(from: nextSlot, to: index, count: followingCount)
            }
            count = count.subtract.saturating(.one)
            return element
        }

        @inlinable
        static func linearInsert(
            _ element: consuming Element,
            at index: Index<Element>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            precondition(index <= count.map(Ordinal.init), "Index out of bounds")
            storage.moveInitialize(from: index, to: index + .one, count: linearFollowing(index, count: count))
            storage.initialize(at: index, to: consume element)
            count = count.add.saturating(.one)
        }

        @inlinable
        static func linearRemove(
            range: Swift.Range<Index<Element>>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            precondition(range.upperBound <= count.map(Ordinal.init), "Range out of bounds")
            guard !range.isEmpty else { return }
            storage.deinitialize(range: range)
            linearClose(emptied: range, count: &count, storage: &storage)
        }

        @inlinable
        static func linearClose(
            emptied range: Swift.Range<Index<Element>>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            precondition(range.upperBound <= count.map(Ordinal.init), "Range out of bounds")
            let following = linearFollowing(range.upperBound, count: count)
            storage.moveInitialize(from: range.upperBound, to: range.lowerBound, count: following)
            count = Tagged<Element, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal)).add.saturating(following)
        }

        @inlinable
        static func linearFollowing(
            _ index: Index<Element>,
            count: Tagged<Element, Cardinal>
        ) -> Tagged<Element, Cardinal> {
            count.subtract.saturating(Tagged<Element, Cardinal>(_unchecked: Cardinal(index.ordinal)))
        }

        @inlinable
        static func linearReplace(
            at index: Index<Element>,
            with newElement: consuming Element,
            storage: inout Self
        ) -> Element {
            let old = storage.move(at: index)
            storage.initialize(at: index, to: consume newElement)
            return old
        }

        @inlinable
        static func linearConsumeBack(
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Element {
            precondition(count > .zero, "Cannot remove the last element of an empty buffer")
            let newCount = count.subtract.saturating(.one)
            let element = storage.move(at: newCount.map(Ordinal.init))
            count = newCount
            return element
        }

        @inlinable
        static func linearSwap(
            at i: Index<Element>,
            with j: Index<Element>,
            storage: inout Self
        ) {
            storage.swapAt(i, j)
        }

        @inlinable
        static func linearDeinitializeAll(
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            if count > .zero {
                storage.deinitialize(range: Index<Element>(_unchecked: .zero)..<(Index<Element>(_unchecked: .zero) + count))
            }
            count = .zero
        }

        @inlinable
        static func linearTruncate(
            to newCount: Tagged<Element, Cardinal>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            guard newCount < count else { return }
            let start: Index<Element> = newCount.map(Ordinal.init)
            storage.deinitialize(
                range: start..<(start + count.subtract.saturating(newCount))
            )
            count = newCount
        }
    }
#endif
