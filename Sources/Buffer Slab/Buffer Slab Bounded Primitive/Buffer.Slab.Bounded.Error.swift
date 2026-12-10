#if Slab
    import Affine
    import Ordinal

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @frozen public enum Error: Swift.Error, Sendable, Equatable {

            case capacityExceeded
        }
    }
#endif
