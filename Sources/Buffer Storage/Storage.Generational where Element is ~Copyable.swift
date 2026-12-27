#if Storage
    public import Index
    public import Memory
    public import Storage

    extension Storage.Generational
    where Allocation == Memory.Allocator<Memory.Heap>.Pool, Element: ~Copyable {

        @inlinable
        package static func allocated(slotCapacity: Index<Element>.Count) -> Self {
            do throws(Memory.Pool.Error) {
                return try Self(slotCapacity: slotCapacity)
            } catch {
                preconditionFailure("the capacity is zero or does not fit in the address space")
            }
        }

        @inlinable
        package mutating func grow(to slotCapacity: Index<Element>.Count) {
            do throws(Memory.Pool.Error) {
                try reserve(minimum: slotCapacity)
            } catch {
                preconditionFailure("the capacity does not fit in the address space")
            }
        }
    }
#endif
