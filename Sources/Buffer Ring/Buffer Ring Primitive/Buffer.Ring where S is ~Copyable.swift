#if Ring
    import Cardinal
    import Carrier
    import Difference
    import Index
    import Iterator
    import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Store
    import Tagged

    extension Buffer.Ring where S: ~Copyable {

        @usableFromInline
        package var _header: Header { header }

        @usableFromInline
        package var _storage: S {
            _read { yield storage }
        }

        @usableFromInline
        package mutating func _drain(_ body: (consuming S.Element) -> Void) {
            while !header.isEmpty {
                body(Self._popFront(header: &header, storage: &storage))
            }
            header.head = .zero
        }
    }
#endif
