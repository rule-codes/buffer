@frozen
public enum Buffer<S: ~Copyable> {}

extension Buffer where S: ~Copyable {

    public typealias Position = Link<1>.Position

    public typealias Retention = Bit.Vector.Retention
}
