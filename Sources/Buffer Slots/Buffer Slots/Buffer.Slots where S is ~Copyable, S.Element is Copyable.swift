#if Slots
    import Affine
    public import Buffer
    import Cardinal
    import Carrier
    public import Index
    public import Memory
    public import Memory_Small
    import Ordinal
    import Property
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Slots where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public func payload(at slot: Index<S.Element>) throws(Self.Error) -> S.Element {
            guard slot < storage.capacity else { throw .bounds }
            return storage[slot]
        }

        @inlinable
        public mutating func set(payload value: S.Element, at slot: Index<S.Element>) throws(Self.Error) {
            guard slot < storage.capacity else { throw .bounds }
            storage[slot] = value
        }
    }

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        public mutating func fill<M: BitwiseCopyable, E: BitwiseCopyable>(payload value: E)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            storage.elements.fill(with: value)
        }
    }

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        public borrowing func clone<M: BitwiseCopyable, E: BitwiseCopyable>() -> Self
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            Self(
                header: header,
                storage: Store.Split(
                    lanes: unsafe storage.lanes.copy(.linear(count: storage.lanes.capacity)),
                    elements: unsafe storage.elements.copy(.linear(count: storage.elements.capacity))
                )
            )
        }
    }
#endif
