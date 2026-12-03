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
            let slot = count.map { Ordinal($0.rawValue) }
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
                let secondSlot = Tagged<Element, Cardinal>.one.map { Ordinal($0.rawValue) }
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
            let element = storage.move(at: newCount.map { Ordinal($0.rawValue) })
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
            let start: Index<Element> = newCount.map { Ordinal($0.rawValue) }
            storage.deinitialize(
                range: start..<(start + count.subtract.saturating(newCount))
            )
            count = newCount
        }
    }
#endif
