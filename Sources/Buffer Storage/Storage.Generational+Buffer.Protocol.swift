#if Storage
    public import Buffer
    public import Index
    public import Ordinal
    public import Storage
    public import Tagged

    extension Storage.Generational: Buffer.`Protocol` where Allocation: ~Copyable, Element: ~Copyable {

        @inlinable
        public func occupied(from slot: Index<Element>) -> Index<Element> {
            let end = capacity.map(Ordinal.init)
            var slot = slot
            while slot < end, handle(at: slot) == nil { slot = slot.successor.saturating() }
            return slot
        }
    }
#endif
