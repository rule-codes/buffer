#if Linear || Ring || Slab || Slots
    public import Memory
    public import Storage
    public import Index

    extension Storage.Contiguous where Allocation: ~Copyable, Element: ~Copyable {

        @inlinable
        package static func allocated<Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Index<Element>.Count
        ) -> Self where Allocation == Memory.Allocator<Resource> {
            do throws(Self.Error) {
                return try Self(minimumCapacity: minimumCapacity)
            } catch {
                preconditionFailure("the capacity does not fit in the address space")
            }
        }
    }
#endif
