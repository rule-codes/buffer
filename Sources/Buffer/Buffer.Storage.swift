import Index
public import Store

extension Buffer where S: ~Copyable {

    @frozen
    public struct Storage<Base: ~Copyable>: ~Copyable where Base: Store::Store.`Protocol` {

        public private(set) var base: Base

        public let capacity: Buffer.Capacity<Base.Element>

        public init(base: consuming Base) {
            self.capacity = Buffer.Capacity(base.capacity)
            self.base = base
        }
    }
}

extension Buffer.Storage: Swift.Sendable where S: Swift.Sendable & ~Copyable, Base: Swift.Sendable & ~Copyable {}
extension Buffer.Storage: Swift.Equatable where S: Swift.Equatable, Base: Swift.Equatable {}
