#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    extension `Buffer.Linear Tests` {
        @Suite
        struct `Result Builder` {
            @Suite struct Unit {}
            @Suite struct Integration {}
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder` {
        @Suite struct `Edge Case` {}

        @Suite struct `Non Copyable` {}

        @Suite struct `Static Methods` {}
    }

    private struct Move: ~Copyable {
        let value: Int
        init(_ value: Int) { self.value = value }
    }

    extension `Buffer.Linear Tests`.`Result Builder` {
        fileprivate static func collected(
            _ buffer: consuming Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
        ) -> [Int] {
            var rest = consume buffer
            var result: [Int] = []
            while !rest.isEmpty {
                result.append(rest.remove(from: .front))
            }
            return result
        }

        fileprivate static func collected(
            _ buffer: consuming Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear
        ) -> [Int] {
            var rest = consume buffer
            var result: [Int] = []
            while !rest.isEmpty {
                let m = rest.remove(from: .front)
                result.append(m.value)
            }
            return result
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder`.Unit {

        @Test
        func `Single element expression`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear { 42 }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [42])
        }

        @Test
        func `Multiple element expressions`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
                3
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3])
        }

        @Test
        func `Two element block drains and terminates`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2])
        }

        @Test
        func `Optional element - some`() {
            let value: Int? = 42
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear { value }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [42])
        }

        @Test
        func `Optional element - none`() {
            let value: Int? = nil
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear { value }
            let isEmpty = buffer.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `Mixed elements and optionals`() {
            let some: Int? = 2
            let none: Int? = nil
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                some
                none
                3
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3])
        }

        @Test
        func `Empty block`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {}
            let isEmpty = buffer.isEmpty
            #expect(isEmpty)
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder`.Unit {

        @Test
        func `Conditional include`() {
            let include = true
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                if include {
                    2
                }
                3
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3])
        }

        @Test
        func `Conditional exclude`() {
            let include = false
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                if include {
                    2
                }
                3
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 3])
        }

        @Test
        func `If-else first branch`() {
            let condition = true
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                if condition {
                    1
                } else {
                    2
                }
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1])
        }

        @Test
        func `If-else second branch`() {
            let condition = false
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                if condition {
                    1
                } else {
                    2
                }
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [2])
        }

        @Test
        func `Limited availability passthrough`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                if #available(macOS 26, iOS 26, *) {
                    2
                }
                3
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3])
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder`.`Edge Case` {

        @Test
        func `Deeply nested conditionals`() {
            let a = true
            let b = false
            let c = true
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                0
                if a {
                    1
                    if b {
                        2
                    } else {
                        3
                        if c {
                            4
                        }
                    }
                }
                99
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [0, 1, 3, 4, 99])
        }

        @Test
        func `Many elements`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
                3
                4
                5
                6
                7
                8
                9
                10
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == Swift::Array(1...10))
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder`.Integration {

        @Test
        func `Builder result is mutable`() {
            var buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
                3
            }
            buffer.append(4)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3, 4])
        }

        @Test
        func `Empty builder composes with append`() {
            var buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {}
            let isEmpty = buffer.isEmpty
            #expect(isEmpty)
            buffer.append(1)
            buffer.append(2)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2])
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder`.`Non Copyable` {

        @Test
        func `Builder with single noncopyable element`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>
            >.Linear {
                Move(42)
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [42])
        }

        @Test
        func `Builder with multiple noncopyable elements`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>
            >.Linear {
                Move(1)
                Move(2)
                Move(3)
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3])
        }

        @Test
        func `Builder with conditional noncopyable element - included`() {
            let include = true
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>
            >.Linear {
                Move(1)
                if include {
                    Move(2)
                }
                Move(3)
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 2, 3])
        }

        @Test
        func `Builder with conditional noncopyable element - excluded`() {
            let include = false
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>
            >.Linear {
                Move(1)
                if include {
                    Move(2)
                }
                Move(3)
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [1, 3])
        }

        @Test
        func `Builder with if-else noncopyable`() {
            let condition = true
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>
            >.Linear {
                if condition {
                    Move(10)
                } else {
                    Move(20)
                }
            }
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(buffer) == [10])
        }

        @Test
        func `Empty noncopyable builder`() {
            let buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Move>
            >.Linear {}
            let isEmpty = buffer.isEmpty
            #expect(isEmpty)
        }
    }

    extension `Buffer.Linear Tests`.`Result Builder`.`Static Methods` {

        @Test
        func `buildExpression single element`() {
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildExpression(42)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [42])
        }

        @Test
        func `buildExpression existing buffer`() {
            let input: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
                3
            }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildExpression(input)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [1, 2, 3])
        }

        @Test
        func `buildExpression optional - some`() {
            let value: Int? = 42
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildExpression(value)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [42])
        }

        @Test
        func `buildExpression optional - none`() {
            let value: Int? = nil
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildExpression(value)
            let isEmpty = result.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `buildPartialBlock first`() {
            let first: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
                3
            }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildPartialBlock(first: first)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [1, 2, 3])
        }

        @Test
        func `buildPartialBlock first void`() {
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildPartialBlock(first: ())
            let isEmpty = result.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `buildPartialBlock accumulated and next`() {
            let acc: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
            }
            let next: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                3
                4
            }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildPartialBlock(
                    accumulated: acc,
                    next: next
                )
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [1, 2, 3, 4])
        }

        @Test
        func `buildBlock empty`() {
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildBlock()
            let isEmpty = result.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `buildOptional some`() {
            let component: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear? =
                Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear {
                    1
                    2
                }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildOptional(component)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [1, 2])
        }

        @Test
        func `buildOptional none`() {
            let component: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear? = nil
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildOptional(component)
            let isEmpty = result.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `buildEither first`() {
            let first: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                1
                2
            }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildEither(first: first)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [1, 2])
        }

        @Test
        func `buildEither second`() {
            let second: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear = Buffer<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
            >.Linear {
                3
                4
            }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildEither(second: second)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [3, 4])
        }

        @Test
        func `buildLimitedAvailability passthrough`() {
            let component: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear =
                Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear {
                    1
                    2
                    3
                }
            let result = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Builder
                .buildLimitedAvailability(component)
            #expect(`Buffer.Linear Tests`.`Result Builder`.collected(result) == [1, 2, 3])
        }
    }
#endif
