#if Slab
    import Affine
    import Index
    import Ordinal

    extension Buffer.Slab.Inline where S: ~Copyable {

        @frozen public enum Error: Swift.Error, Sendable, Equatable {

            case capacityExceeded
        }
    }
#endif
