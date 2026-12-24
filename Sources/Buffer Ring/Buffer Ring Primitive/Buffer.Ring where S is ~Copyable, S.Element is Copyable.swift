#if Ring
    public import Cardinal
    import Carrier
    import Difference
    import Index
    import Iterator
    public import Memory
    import Memory_Small
    public import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Store
    public import Tagged

    extension Buffer.Ring where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public static func linearize<Resource: Memory.Growable & ~Copyable>(
            header: Header,
            source: borrowing Storage<Memory.Allocator<Resource>>.Contiguous<S.Element>,
            to destination: inout Storage<Memory.Allocator<Resource>>.Contiguous<S.Element>
        ) {
            var copied = Tagged<S.Element, Cardinal>.zero
            header.initialization.forEach { range in
                let lower = Int(bitPattern: range.lowerBound)
                let upper = Int(bitPattern: range.upperBound)
                let run = source.span(count: Tagged<S.Element, Cardinal>(UInt(upper))).extracting(lower..<upper)
                destination.append(count: &copied, addingCapacity: _width(of: range)) { output in
                    for position in run.indices { output.append(run[position]) }
                }
            }
        }

        @inlinable
        public static func copy<Resource: Memory.Growable & ~Copyable>(
            header: Header,
            source: borrowing Storage<Memory.Allocator<Resource>>.Contiguous<S.Element>,
            to destination: inout Storage<Memory.Allocator<Resource>>.Contiguous<S.Element>
        ) {
            linearize(header: header, source: source, to: &destination)
        }
    }
#endif
