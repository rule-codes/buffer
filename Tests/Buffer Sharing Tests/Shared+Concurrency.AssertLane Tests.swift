#if Sharing
    import Cardinal
    import Carrier
    import Memory_Small
    import Ordinal
    import Property
    import Tagged

    #if DEBUG

        import Buffer_Sharing
        import Buffer
        import Buffer_Linear
        import Storage
        import Memory
        import Index
        import Testing

        private typealias HeapColumn<E: ~Copyable> =
            Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear
        private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared

        private func makeShared<E>(capacity: UInt) -> SharedColumn<E> {
            SharedColumn<E>(HeapColumn<E>(minimumCapacity: Tagged<E, Cardinal>(capacity)))
        }

        enum `Shared+Concurrency.AssertLane Tests` {}

        extension `Shared+Concurrency.AssertLane Tests` {
            @Suite
            struct `Shared Assert Lane Death Tests` {

                #if os(macOS) || os(Linux) || os(Windows)
                    @Test(.timeLimit(.minutes(1)))
                    func `appendAssumingUnique on a shared box dies in debug`() async {
                        await #expect(processExitsWith: .failure) {
                            var a: SharedColumn<Int> = makeShared(capacity: 4)
                            a.append(1)
                            let b = a
                            a.append(assumingUnique: 2)
                            _ = b
                        }
                    }
                #endif

                #if os(macOS) || os(Linux) || os(Windows)
                    @Test(.timeLimit(.minutes(1)))
                    func `removeLastAssumingUnique on a shared box dies in debug`() async {
                        await #expect(processExitsWith: .failure) {
                            var a: SharedColumn<Int> = makeShared(capacity: 4)
                            a.append(1)
                            let b = a
                            _ = a.remove(assumingUnique: .back)
                            _ = b
                        }
                    }
                #endif

                #if os(macOS) || os(Linux) || os(Windows)
                    @Test(.timeLimit(.minutes(1)))
                    func `withMutableSpanAssumingUnique on a shared box dies in debug`() async {
                        await #expect(processExitsWith: .failure) {
                            var a: SharedColumn<Int> = makeShared(capacity: 4)
                            a.append(1)
                            let b = a
                            a.withMutableSpan(assumingUnique: { span in
                                span[0] = 99
                            })
                            _ = b
                        }
                    }
                #endif

                @Test
                func `assumingUnique spellings succeed on a truly unique box`() {
                    var a: SharedColumn<Int> = makeShared(capacity: 4)
                    a.append(assumingUnique: 1)
                    a.append(assumingUnique: 2)
                    a.withMutableSpan(assumingUnique: { span in
                        span[0] = 10
                    })
                    let last = a.remove(assumingUnique: .back)
                    #expect(last == 2)
                    let first = a[.zero]
                    #expect(first == 10)
                    let n = a.count
                    #expect(n == Tagged<Int, Cardinal>(1))
                }

                @Test
                func `the gate restores uniqueness so a post-detach assumingUnique is lawful`() {
                    var a: SharedColumn<Int> = makeShared(capacity: 4)
                    a.append(1)
                    let b = a
                    a.unshare()
                    a.append(assumingUnique: 2)
                    let aCount = a.count
                    let bCount = b.count
                    #expect(aCount == Tagged<Int, Cardinal>(2))
                    #expect(bCount == Tagged<Int, Cardinal>(1))
                }
            }
        }

    #endif
#endif
