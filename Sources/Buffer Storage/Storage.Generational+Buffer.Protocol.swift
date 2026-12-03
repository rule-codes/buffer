#if Storage
    public import Buffer
    public import Storage

    extension Storage.Generational: Buffer.`Protocol` where Allocation: ~Copyable, Element: ~Copyable {}
#endif
