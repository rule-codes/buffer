#if Storage
    public import Memory
    public import Storage

    extension Storage.Generational
    where Allocation == Memory.Allocator<Memory.Heap>.Pool, Element: ~Copyable {

        @inlinable
        package static func opening(single: Bool) -> Self {
            do throws(Memory.Pool.Error) {
                return try Self(slotCapacity: single ? 1 : 4)
            } catch {
                preconditionFailure("four slots fit in the address space")
            }
        }
    }
#endif
