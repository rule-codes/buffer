#if Linear
    public import Cardinal
    import Index
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    public import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public static func copy<Resource: Memory.Growable & ~Copyable>(
            header: Header,
            source: borrowing Storage<Memory.Allocator<Resource>>.Contiguous<S.Element>,
            to destination: inout Storage<Memory.Allocator<Resource>>.Contiguous<S.Element>
        ) {
            source.copy(to: &destination, count: header.count)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public mutating func append<E, Resource: Memory.Growable & ~Copyable>(
            contentsOf elements: some Swift::Sequence<E>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            _makeRoom(for: header.count.add.saturating(Tagged<E, Cardinal>(UInt(elements.underestimatedCount))))
            var rest = edit { (output: inout Span<E>.Output) in
                unsafe output.withUnsafeMutableBufferPointer { buffer, initialized in
                    let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[initialized...])
                    let (rest, written) = unsafe free.initialize(from: elements)
                    initialized += written
                    return rest
                }
            }
            while let element = rest.next() { append(element) }
        }
    }
#endif
