#if Slab
    import Affine
    import Ordinal

    extension Buffer.Slab.Bounded where S: ~Copyable {

        // UNFROZEN: error cases may grow
        public enum Error: Swift.Error, Sendable, Equatable {

            case capacityExceeded
        }
    }
#endif
