#if Linked
    public import Buffer

    extension Buffer.Linked where S: ~Copyable {

        @frozen public enum Error: Swift::Error, Sendable, Equatable {

            case capacityExceeded
        }
    }
#endif
