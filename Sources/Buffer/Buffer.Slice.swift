extension Buffer where S: ~Copyable {

    @frozen
    public struct Slice<Element: ~Copyable>: ~Copyable, ~Escapable {
        @usableFromInline
        let _span: Swift::Span<Element>

        @_lifetime(copy span)
        @inlinable
        public init(_ span: consuming Swift::Span<Element>) {
            self._span = span
        }
    }
}

extension Buffer.Slice where S: ~Copyable, Element: ~Copyable {

    @inlinable
    public var count: Int { _span.count }

    @inlinable
    public var isEmpty: Bool { _span.isEmpty }

    @_lifetime(borrow self)
    @inlinable
    public borrowing func span() -> Swift::Span<Element> {
        _span
    }

    @_lifetime(copy self)
    @inlinable
    public borrowing func extracting(_ bounds: Range<Int>) -> Buffer.Slice<Element>? {
        guard bounds.lowerBound >= 0, bounds.upperBound <= _span.count else { return nil }
        return Buffer.Slice(_span.extracting(bounds))
    }
}

extension Buffer.Slice: Swift.Sendable where S: Swift.Sendable, Element: Swift.Sendable {}
