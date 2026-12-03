#if Linear
    import Cardinal
    import Index
    import Ordinal
    import Ownership
    public import Property
    import Span
    import Storage
    public import Store
    import Tagged

    extension Buffer.Linear.Bounded where S: ~Copyable {

        public enum Peek {}
    }

    extension Buffer.Linear.Bounded.Peek where S: ~Copyable {

        public typealias View = Property<Buffer<S>.Linear.Peek, Buffer<S>.Linear.Bounded>.Borrow.Typed<
            S.Element
        >
    }
#endif
