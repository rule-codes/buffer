#if Sharing
    public import Buffer
    public import Cardinal
    import Carrier
    public import Index
    import Memory
    import Ordinal
    public import Ownership
    import Property
    public import Store
    public import Tagged

    extension __BufferShared: Store.`Protocol` where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public var capacity: Tagged<Element, Cardinal> { unsafe box.unguarded.capacity }

        @inlinable
        public subscript(slot: Index<Element>) -> Element {
            _read { yield unsafe box.unguarded[slot] }
            _modify {
                unshare()
                yield unsafe &box.unguarded[slot]
            }
        }

        @inlinable
        public mutating func initialize(at slot: Index<Element>, to element: consuming Element) {
            unshare()
            unsafe box.unguarded.initialize(at: slot, to: element)
        }

        @inlinable
        public mutating func move(at slot: Index<Element>) -> Element {
            unshare()
            return unsafe box.unguarded.move(at: slot)
        }

        @inlinable
        public mutating func swapAt(_ i: Index<Element>, _ j: Index<Element>) {
            unshare()
            unsafe box.unguarded.swapAt(i, j)
        }

        @inlinable
        public mutating func unshare() {
            guard !box.isUnique else { return }
            box.unshare()
        }

    }

    extension __BufferShared: Buffer.`Protocol` where Element: ~Copyable, B: ~Copyable {

        @inlinable
        public var count: Tagged<Element, Cardinal> { unsafe box.unguarded.count }

        @inlinable
        public func occupied(from slot: Index<Element>) -> Index<Element> { unsafe box.unguarded.occupied(from: slot) }
    }
#endif
