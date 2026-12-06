public import Ordinal

extension Model {

    public enum Element {}
}

extension Model.Element {

    public struct Tracked: ~Copyable {
        public let id: Ordinal
        public let group: Ordinal
        public let serial: Ordinal
        private let census: Model.Census

        public init(id: Ordinal, group: Ordinal = .zero, census: Model.Census) {
            self.id = id
            self.group = group
            self.census = census
            self.serial = census.mint()
        }

        deinit {
            census.record(death: serial)
        }
    }
}
