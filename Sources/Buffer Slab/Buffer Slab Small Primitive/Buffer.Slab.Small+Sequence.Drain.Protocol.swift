#if Slab
    import Affine
    public import Cardinal
    public import Index
    public import Memory_Allocator
    public import Memory_Small
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Small where S: ~Copyable {

        @usableFromInline
        static var _inlineSlotLimit: Index::Index<Bit::Bit> {
            Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(inlineCapacity))).map(Ordinal.init)
        }

        @inlinable
        public init() {
            self.init(
                _storage: .inline(Buffer.Slab.Inline<inlineCapacity>())
            )
        }

        @inlinable
        public var isSpilled: Bool {
            switch _storage {
            case .heap: return true
            case .inline: return false
            }
        }

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> {
            switch _storage {
            case .heap(let buf): return buf.occupancy
            case .inline(let buf): return buf.occupancy
            }
        }

        @inlinable
        public var count: Tagged<Element, Cardinal> { occupancy.retag(Element.self) }

        @inlinable
        public var isEmpty: Bool {
            switch _storage {
            case .heap(let buf): return buf.isEmpty
            case .inline(let buf): return buf.isEmpty
            }
        }

        @inlinable
        public var isFull: Bool {
            switch _storage {
            case .heap(let buf): return buf.isFull
            case .inline(let buf): return buf.isFull
            }
        }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            switch _storage {

            case .heap(let buf): return buf.isOccupied(at: slot)

            case .inline(let buf):
                return slot < Self._inlineSlotLimit && buf.isOccupied(at: slot)
            }
        }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            switch _storage {
            case .heap(let buf): return buf.vacancy()
            case .inline(let buf): return buf.vacancy()
            }
        }

        @available(*, deprecated, renamed: "vacancy()")
        @inlinable
        public func firstVacant() -> Index::Index<Bit::Bit>? {
            vacancy()
        }

        @inlinable
        public mutating func insert<E>(_ element: consuming E, at slot: Index::Index<Bit::Bit>)
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            switch _storage {
            case .heap(var buf):
                if !(slot < buf.capacity.map(Ordinal.init)) {
                    buf = Self._grow(consume buf, coveringAtLeast: slot)
                }
                buf.insert(consume element, at: slot)
                self = Self(_storage: .heap(consume buf))

            case .inline(var buf):
                if !buf.isFull, slot < Self._inlineSlotLimit {
                    buf.insert(consume element, at: slot)
                    self = Self(_storage: .inline(consume buf))
                } else {
                    self = Self(_storage: .inline(consume buf))
                    _spillToHeapMoving(coveringAtLeast: slot)
                    guard case .heap(var buf) = _storage else {
                        fatalError("expected heap mode after spill")
                    }
                    buf.insert(consume element, at: slot)
                    self = Self(_storage: .heap(consume buf))
                }
            }
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element {
            switch _storage {
            case .heap(var buf):
                let element = buf.remove(at: slot)
                self = Self(_storage: .heap(consume buf))
                return element

            case .inline(var buf):
                precondition(slot < Self._inlineSlotLimit, "slot exceeds inlineCapacity")
                let element = buf.remove(at: slot)
                self = Self(_storage: .inline(consume buf))
                return element
            }
        }

        @inlinable
        public mutating func update(at slot: Index::Index<Bit::Bit>, with element: consuming S.Element) -> S.Element {
            switch _storage {
            case .heap(var buf):
                let old = buf.update(at: slot, with: consume element)
                self = Self(_storage: .heap(consume buf))
                return old

            case .inline(var buf):
                precondition(slot < Self._inlineSlotLimit, "slot exceeds inlineCapacity")
                let old = buf.update(at: slot, with: consume element)
                self = Self(_storage: .inline(consume buf))
                return old
            }
        }

        @inlinable
        public mutating func removeAll() {
            switch _storage {
            case .heap(var buf):
                buf.removeAll()
                self = Self(_storage: .inline(Buffer.Slab.Inline<inlineCapacity>()))
                _ = consume buf

            case .inline(var buf):
                buf.removeAll()
                self = Self(_storage: .inline(consume buf))
            }
        }

        /// Moves every element of `heap` into a larger heap slab whose capacity
        /// covers `slot`, keeping each element at its slot.
        @usableFromInline
        static func _grow<E>(
            _ heap: consuming Buffer.Slab,
            coveringAtLeast slot: Index::Index<Bit::Bit>
        ) -> Buffer.Slab
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            var old = heap
            let oldCapacity = Int(bitPattern: old.capacity)
            let requiredForSlot = Int(bitPattern: slot) + 1
            let newCapacity = Tagged<E, Cardinal>(
                _unchecked: Cardinal(UInt(Swift.max(requiredForSlot, oldCapacity * 2)))
            )
            var grown = Buffer.Slab(minimumCapacity: newCapacity)
            old.occupied.forEach { occupied in
                grown.insert(old.remove(at: occupied), at: occupied)
            }
            return grown
        }

        @usableFromInline
        mutating func _spillToHeapMoving<E>(coveringAtLeast slot: Index::Index<Bit::Bit>)
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            switch _storage {
            case .heap(let buf):
                self = Self(_storage: .heap(consume buf))
                return

            case .inline(var buf):
                let requiredForSlot = Int(slot.underlying.rawValue + 1)
                let newCapacity = Tagged<E, Cardinal>(
                    _unchecked: Cardinal(UInt(Swift.max(requiredForSlot, inlineCapacity * 2)))
                )
                var heap = Buffer.Slab(minimumCapacity: newCapacity)

                var slot = Index::Index<Bit::Bit>(_unchecked: Ordinal(0))
                let end = Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(inlineCapacity))).map(
                    Ordinal.init
                )
                while slot < end {
                    if buf.isOccupied(at: slot) {
                        heap.insert(buf.remove(at: slot), at: slot)
                    }
                    slot = Index::Index<Bit::Bit>(_unchecked: Ordinal(slot.underlying.rawValue + 1))
                }

                self = Self(_storage: .heap(consume heap))

            }
        }
    }

    extension Buffer.Slab.Small: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            switch _storage {
            case .heap(var buf):
                buf.drain(body)
                self = Self(_storage: .inline(Buffer.Slab.Inline<inlineCapacity>()))
                _ = consume buf

            case .inline(var buf):
                buf.drain(body)
                self = Self(_storage: .inline(consume buf))
            }
        }
    }

    extension Buffer.Slab.Small where S: ~Copyable {

        @inlinable
        public var drain: Property<Sequence.Drain, Self>.Inout {
            mutating _read {
                yield Property<Sequence.Drain, Self>.Inout(&self)
            }
            mutating _modify {
                var accessor = Property<Sequence.Drain, Self>.Inout(&self)
                yield &accessor
            }
        }
    }
#endif
