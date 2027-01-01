#if Ring
    import Buffer_Ring
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    private typealias Bounded = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded

    private func elements(of ring: borrowing Bounded) -> [Int] {
        var elements: [Int] = []
        ring.forEach { elements.append($0) }
        return elements
    }

    private func head(of ring: consuming Bounded?) -> Index<Int>? {
        guard let ring else { return nil }
        return ring.head
    }

    @Suite
    struct `Buffer.Ring.Bounded Capacity Tests` {

        @Test
        func `a head outside the capacity makes no ring`() {
            #expect(head(of: Bounded(minimumCapacity: .init(clamping: 5), head: 4)) == 4)
            #expect(head(of: Bounded(minimumCapacity: .init(clamping: 5), head: 5)) == nil)
            #expect(head(of: Bounded(minimumCapacity: .init(clamping: 0), head: 0)) == 0)
        }

        @Test
        func `as many elements as the capacity fit, one more throws`() throws {
            let full = try Bounded([1, 2, 3], capacity: 3)
            #expect(elements(of: full) == [1, 2, 3])
            #expect(throws: Bounded.Error.capacityExceeded) { _ = try Bounded([1, 2, 3], capacity: 2) }
            let built = try Bounded(minimumCapacity: .init(clamping: 2)) {
                1
                2
            }
            #expect(elements(of: built) == [1, 2])
        }

        @Test
        func `elements pushed to the front come before the others`() {
            var ring = Bounded(minimumCapacity: .init(clamping: 3))
            ring.push(2, to: .front)
            ring.push(1, to: .front)
            ring.push(3, to: .back)
            #expect(elements(of: ring) == [1, 2, 3])
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `writing at the count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = Bounded(minimumCapacity: .init(clamping: 4))
                    ring.push(1, to: .back)
                    ring[1] = 2
                }
            }

            @Test(.hang)
            func `initialize past the count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = Bounded(minimumCapacity: .init(clamping: 4))
                    ring.initialize(at: 1, to: 1)
                }
            }

            @Test(.hang)
            func `initialize on a full ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = Bounded(minimumCapacity: .init(clamping: 1))
                    ring.initialize(at: 0, to: 1)
                    ring.initialize(at: 1, to: 2)
                }
            }

            @Test(.hang)
            func `move from an empty ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = Bounded(minimumCapacity: .init(clamping: 1))
                    _ = ring.move(at: 0)
                }
            }

            @Test(.hang)
            func `move between the front and the back traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = Bounded(minimumCapacity: .init(clamping: 3))
                    for element in 0..<3 { ring.push(element, to: .back) }
                    _ = ring.move(at: 1)
                }
            }
        #endif
    }
#endif
