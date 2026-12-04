extension Buffer where S: ~Copyable {

    public typealias Position = __BufferPosition
}

@frozen
public enum __BufferPosition: Sendable, Equatable {
    case front
    case back
}
