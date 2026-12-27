#if Linked
    public import Buffer
    internal import Storage
    public import Store

    // TRACKING: rule-codes/toolchain-issues#118
    // These extensions are in a file of their own: in one file with the extension of insert and remove, the
    // Windows compiler does not end when a package also takes memory with the trait Lock or Cursor.
    extension Buffer.Linked where S: ~Copyable, S: Store.Generational.`Protocol` {

        @inlinable
        public mutating func removeAll<E: ~Copyable>()
        where S.Element == Buffer<E>.Node<N> {
            while _removeFront() as E? != nil {}
        }
    }

    extension Buffer.Linked where S: ~Copyable, S: Store.Generational.`Protocol` {

        @inlinable
        public func forEach<E: ~Copyable, Failure: Swift::Error>(
            _ body: (borrowing E) throws(Failure) -> Void
        ) throws(Failure)
        where S.Element == Buffer<E>.Node<N> {
            var cursor = head
            while let handle = cursor {
                try body(storage[handle].element)
                cursor = storage[handle].next
            }
        }

        @inlinable
        public func forEach<E: ~Copyable, Failure: Swift::Error>(
            from position: Buffer.Position,
            _ body: (borrowing E) throws(Failure) -> Void
        ) throws(Failure)
        where S.Element == Buffer<E>.Node<N> {
            guard position == .back else { return try forEach(body) }
            guard N >= 2 else { return try _forEachWalkingBack(body) }
            var cursor = tail
            while let handle = cursor {
                try body(storage[handle].element)
                cursor = storage[handle].previous
            }
        }

        @inlinable
        func _forEachWalkingBack<E: ~Copyable, Failure: Swift::Error>(
            _ body: (borrowing E) throws(Failure) -> Void
        ) throws(Failure)
        where S.Element == Buffer<E>.Node<N> {
            var handles: [Store.Generational.Handle] = []
            var cursor = head
            while let handle = cursor {
                handles.append(handle)
                cursor = storage[handle].next
            }
            while let handle = handles.popLast() {
                try body(storage[handle].element)
            }
        }
    }

    extension Buffer.Linked where S: ~Copyable, S: Store.Generational.`Protocol` {

        @inlinable
        public func peek<E: ~Copyable, R, Failure: Swift::Error>(
            at position: Buffer.Position,
            _ body: (borrowing E) throws(Failure) -> R
        ) throws(Failure) -> R?
        where S.Element == Buffer<E>.Node<N> {
            guard let handle = position == .front ? head : tail else { return nil }
            return try body(storage[handle].element)
        }

    }
#endif
