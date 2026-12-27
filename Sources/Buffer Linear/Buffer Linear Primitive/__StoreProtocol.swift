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
        ) -> Element? {
            guard count > .zero else { return nil }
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
        ) -> Element? {
            guard index < count.map(Ordinal.init) else { return nil }
            let element = storage.move(at: index)
            let nextSlot = index.successor.saturating()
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
        ) -> Element? {
            guard index <= count.map(Ordinal.init) else { return element }
            storage.moveInitialize(from: index, to: index.successor.saturating(), count: linearFollowing(index, count: count))
            storage.initialize(at: index, to: consume element)
            count = count.add.saturating(.one)
            return nil
        }

        @inlinable
        static func linearRemove(
            range: Swift.Range<Index<Element>>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Bool {
            guard range.upperBound <= count.map(Ordinal.init) else { return false }
            guard !range.isEmpty else { return true }
            storage.deinitialize(range: range)
            return linearClose(emptied: range, count: &count, storage: &storage)
        }

        @inlinable
        static func linearClose(
            emptied range: Swift.Range<Index<Element>>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Bool {
            guard range.upperBound <= count.map(Ordinal.init) else { return false }
            let following = linearFollowing(range.upperBound, count: count)
            storage.moveInitialize(from: range.upperBound, to: range.lowerBound, count: following)
            count = Tagged<Element, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal)).add.saturating(following)
            return true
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
            count: Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Element? {
            guard index < count.map(Ordinal.init) else { return nil }
            var element = consume newElement
            Swift.swap(&storage[index], &element)
            return element
        }

        @inlinable
        static func linearConsumeBack(
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Element? {
            guard count > .zero else { return nil }
            let newCount = count.subtract.saturating(.one)
            let element = storage.move(at: newCount.map(Ordinal.init))
            count = newCount
            return element
        }

        @inlinable
        static func linearSwap(
            at i: Index<Element>,
            with j: Index<Element>,
            count: Tagged<Element, Cardinal>,
            storage: inout Self
        ) -> Bool {
            let end = count.map(Ordinal.init)
            guard i < end, j < end else { return false }
            storage.swapAt(i, j)
            return true
        }

        @inlinable
        static func linearTruncate(
            to newCount: Tagged<Element, Cardinal>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout Self
        ) {
            let start = newCount.map(Ordinal.init)
            let end = count.map(Ordinal.init)
            guard start < end else { return }
            storage.deinitialize(range: start..<end)
            count = newCount
        }
    }
#endif
