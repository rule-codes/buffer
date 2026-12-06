#if Linked
    public import Buffer_Linked

    public typealias DoublyLinked<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<2>>>.Linked<2>

    public typealias SinglyLinked<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<1>>>.Linked<1>

    public typealias DoublyLinkedShared<E> =
        Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<2>>>.Shared>.Linked<2>

    public typealias SinglyLinkedShared<E> =
        Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<1>>>.Shared>.Linked<1>

    extension Buffer.Linked where S: ~Copyable {

        @inlinable
        public init<E>(_ elements: [E], minimumCapacity: Index<E>.Count) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>> {
            self.init(minimumCapacity: .max(minimumCapacity, Index<E>.Count(UInt(Swift::max(elements.count, 1)))))
            for element in elements {
                try insert(element, at: .back)
            }
        }

        @inlinable
        public init<E>(_ elements: [E], minimumCapacity: Index<E>.Count) throws(Self.Error)
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared {
            self.init(minimumCapacity: .max(minimumCapacity, Index<E>.Count(UInt(Swift::max(elements.count, 1)))))
            for element in elements {
                try insert(element, at: .back)
            }
        }
    }
#endif
