#if Linked
    public import Memory
    public import Buffer_Sharing
    public import Storage
    public import Store

    extension __BufferShared: Store.Generational.`Protocol`
    where Element: ~Copyable, B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element> {}
#endif
