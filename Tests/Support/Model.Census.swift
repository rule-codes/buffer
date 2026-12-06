public import Ordinal

extension Model {

    public final class Census {
        public private(set) var born: [Ordinal] = []
        public private(set) var died: [Ordinal] = []

        public init() {}
    }
}

extension Model.Census {

    public func mint() -> Ordinal {
        let serial = Ordinal(UInt(born.count))
        born.append(serial)
        return serial
    }

    public func record(death serial: Ordinal) {
        died.append(serial)
    }

    public var isExact: Bool {
        born.sorted() == died.sorted()
    }
}
