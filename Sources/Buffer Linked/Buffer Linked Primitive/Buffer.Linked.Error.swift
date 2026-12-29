#if Linked
    public import Buffer

    extension Buffer.Linked where S: ~Copyable {

        // UNFROZEN: error cases may grow
        public enum Error: Swift::Error, Sendable, Equatable {

            case capacityExceeded

            case overflow
        }
    }
#endif
