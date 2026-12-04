extension Buffer where S: ~Copyable {

    /// Whether emptying a buffer keeps its capacity or releases it.
    public typealias Retention = __BufferRetention
}

@frozen
public enum __BufferRetention: Sendable, Hashable {
    /// The capacity stays allocated, ready for new elements.
    case kept
    /// The capacity is given back; the buffer holds no storage.
    case released
}
