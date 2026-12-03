#if Ring
    public import Cardinal
    import Carrier
    public import Cyclic
    public import Difference
    public import Index
    import Iterator
    public import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring.Bounded: Store.`Protocol` where S: Store.Ledgered.`Protocol`, S: ~Copyable {

        @inlinable
        public subscript(slot: Index<S.Element>) -> S.Element {
            _read {
                precondition(
                    slot < header.count.map { Ordinal($0) },
                    "ring: index out of range"
                )
                yield storage[
                    Index.Modular.physical(
                        forLogical: slot,
                        head: header.head,
                        capacity: header.capacity
                    )
                ]
            }
            _modify {
                precondition(
                    slot < header.count.map { Ordinal($0) },
                    "ring: index out of range"
                )
                yield &storage[
                    Index.Modular.physical(
                        forLogical: slot,
                        head: header.head,
                        capacity: header.capacity
                    )
                ]
            }
        }

        @inlinable
        public mutating func initialize(at slot: Index<S.Element>, to element: consuming S.Element) {
            precondition(
                slot == header.count.map { Ordinal($0.rawValue) },
                "ring seam: initialize is lawful only at the back (slot == count)"
            )
            precondition(!header.isFull, "ring seam: initialize on a full ring")
            let tail = Index.Modular.advanced(
                header.head,
                by: Index<S.Element>.Offset(header.count),
                capacity: header.capacity
            )
            storage.initialize(at: tail, to: element)
            header.count = header.count.add.saturating(.one)
            storage.initialization = .init(header)
        }

        @inlinable
        public mutating func move(at slot: Index<S.Element>) -> S.Element {
            precondition(!header.isEmpty, "ring seam: move on an empty ring")
            if slot == .zero {
                let element = storage.move(at: header.head)
                header.head = Index.Modular.successor(of: header.head, capacity: header.capacity)
                header.count = header.count.subtract.saturating(.one)
                storage.initialization = .init(header)
                return element
            }
            let newCount = header.count.subtract.saturating(.one)
            precondition(
                slot == newCount.map { Ordinal($0.rawValue) },
                "ring seam: move is lawful only at the front or the back"
            )
            let last = Index.Modular.advanced(
                header.head,
                by: Index<S.Element>.Offset(newCount),
                capacity: header.capacity
            )
            let element = storage.move(at: last)
            header.count = newCount
            storage.initialization = .init(header)
            return element
        }
    }
#endif
