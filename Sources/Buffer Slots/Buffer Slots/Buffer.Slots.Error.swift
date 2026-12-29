#if Slots
    public import Buffer
    import Store

    extension Buffer.Slots where S: ~Copyable {

        // UNFROZEN: error cases may grow
        public enum Error: Swift.Error, Sendable, Equatable {

            case bounds

            case overflow
        }
    }
#endif
