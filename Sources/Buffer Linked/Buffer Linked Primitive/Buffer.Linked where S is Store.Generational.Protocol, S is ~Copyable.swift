#if Linked
    public import Buffer
    internal import Storage
    public import Store

    extension Buffer.Linked where S: Store.Generational.`Protocol`, S: ~Copyable {

        @inlinable
        public mutating func insert<E: ~Copyable>(_ element: consuming E, at position: Buffer.Position) throws(Self.Error)
        where S.Element == Buffer<E>.Node<N> {
            guard _count < _capacity else { throw .capacityExceeded }
            _link(element, at: position)
        }

        @inlinable
        public mutating func remove<E: ~Copyable>(from position: Buffer.Position) -> E?
        where S.Element == Buffer<E>.Node<N> {
            switch position {
            case .front: _removeFront()
            case .back: _removeBack()
            }
        }

        @inlinable
        mutating func _link<E: ~Copyable>(_ element: consuming E, at position: Buffer.Position)
        where S.Element == Buffer<E>.Node<N> {
            var node = Buffer<E>.Node<N>(element: element, links: InlineArray(repeating: nil))
            switch position {
            case .front:
                node.next = head
                let handle = storage.insert(node)
                if N >= 2, let old = head { storage[old].previous = handle }
                head = handle
                if tail == nil { tail = handle }

            case .back:
                node.previous = tail
                let handle = storage.insert(node)
                if let old = tail { storage[old].next = handle }
                tail = handle
                if head == nil { head = handle }
            }
            _count &+= 1
        }

        @inlinable
        mutating func _removeFront<E: ~Copyable>() -> E?
        where S.Element == Buffer<E>.Node<N> {
            guard let handle = head, let node = storage.remove(handle) else { return nil }
            head = node.next
            if N >= 2, let first = head { storage[first].previous = nil }
            if head == nil { tail = nil }
            _count &-= 1
            return node.element
        }

        @inlinable
        mutating func _removeBack<E: ~Copyable>() -> E?
        where S.Element == Buffer<E>.Node<N> {
            guard let handle = tail, let node = storage.remove(handle) else { return nil }
            tail = node.previous ?? _walk(before: handle)
            if let last = tail { storage[last].next = nil }
            if tail == nil { head = nil }
            _count &-= 1
            return node.element
        }

        @inlinable
        func _walk<E: ~Copyable>(before handle: Store.Generational.Handle) -> Store.Generational.Handle?
        where S.Element == Buffer<E>.Node<N> {
            var found: Store.Generational.Handle? = nil
            var cursor = head
            while let current = cursor, current != handle {
                found = current
                cursor = storage[current].next
            }
            return found
        }
    }

#endif
