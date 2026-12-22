import Buffer
import Index
import Testing

private struct Counted: __BufferProtocol {
    typealias Element = Int
    let count: Index<Int>.Count
}

@Suite
struct `Buffer.Protocol Tests` {

    @Test
    func `a conformer is empty exactly when its count is zero`() {
        #expect(Counted(count: .zero).isEmpty)
        #expect(Counted(count: .one).isEmpty == false)
    }
}
