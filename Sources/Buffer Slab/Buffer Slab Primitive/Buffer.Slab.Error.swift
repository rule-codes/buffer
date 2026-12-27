#if Slab
    extension Buffer.Slab where S: ~Copyable {

        // UNFROZEN: error cases may grow
        public enum Error: Swift.Error, Sendable, Equatable {

            case bounds

            case occupied

            case vacant

            case overflow

            case capacityExceeded
        }
    }
#endif
