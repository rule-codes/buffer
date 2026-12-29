#if Linear || Ring || Slab || Slots
    public import Cardinal
    public import Storage
    public import Tagged

    extension __StorageContiguousCapacity where Element: ~Copyable {

        // TRACKING: rule-codes/Issues#119, until every user hands over a checked capacity.
        @inlinable
        package init(stopping count: Tagged<Element, Cardinal>) {
            do throws(__StorageContiguousError) {
                try self.init(count)
            } catch {
                preconditionFailure("the capacity does not fit in the address space")
            }
        }
    }
#endif
