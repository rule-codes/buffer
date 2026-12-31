#if Linked
    public import Buffer

    extension Buffer.Linked where S: ~Copyable {

        // UNFROZEN: error cases may grow
        public enum Error: Swift::Error, Equatable {

            case capacityExceeded

            case overflow
        }
    }
#endif
