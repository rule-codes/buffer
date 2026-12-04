# buffer

Use this package when you are building a container on top of a `Store.Protocol` conformer and need the vocabulary every buffer shares: a typed capacity, a count of initialized elements, a wrapper that owns the store, and a borrowed view over contiguous elements. Start from `Buffer<S>.Storage<Base>` to own a store, `Buffer<S>.Protocol` to report a count, `Buffer<S>.Capacity<Element>` for capacities and `Buffer<S>.Slice<Element>` to lend out a `Swift.Span<Element>`. The package holds no elements and has no growth, eviction or indexing policy; when raw slots are all you need, use a `Store.Protocol` conformer from `swift-store` directly. `S` only separates one family of buffer types from another and carries no behaviour; pass `Never` when nothing needs separating.

Use this package when you need elements, copyable or not, packed contiguously from slot zero in storage you choose through `S`, with appends at the back. Start from `Buffer.Linear` when the buffer should grow, and from `Buffer.Linear.Bounded` when capacity is a hard ceiling that must never reallocate. Removing from the front is linear time here, because every remaining element shifts down. For a queue, sparse slots or linked nodes, use a sibling package instead: swift-buffer-ring, swift-buffer-slab, swift-buffer-slots or swift-buffer-linked.

Use this package when you need a double-ended circular buffer over a `Store.Protocol` substrate, holding `~Copyable` elements in place: start from `Buffer<S>.Ring` when the buffer may grow, and from `Buffer<S>.Ring.Bounded` when its capacity is fixed and a full buffer must refuse new elements. To embed ring logic in storage you own, use the static operations on `Buffer<S>.Ring` over a `Buffer<S>.Ring.Header`. For a queue or deque with collection semantics, use swift-queue or swift-deque, which build on this package; for a growable buffer without wrap-around, use swift-buffer-linear.

Use this package when you need a fixed set of numbered slots that elements occupy sparsely: you choose the slot, an element stays at that slot until you remove it, and the buffer tracks which slots are occupied with a bitmap. Start from `Buffer<S>.Slab` for heap storage of a capacity chosen at creation, `Buffer<S>.Slab.Inline<wordCount>` for storage held inside the value, or `Buffer<S>.Slab.Small<inlineCapacity>` for inline storage that moves to the heap when it runs out. `Buffer<S>.Slab.Bounded` is heap storage like `Buffer<S>.Slab`, with an array initializer and `peek` in place of the subscript. If you track occupancy yourself in per-slot metadata, use swift-buffer-slots instead.

Use this package when you build an open-addressing structure, such as a Swiss-style hash table, and need a fixed number of slots where each slot has a payload and a small `BitwiseCopyable` metadata value, kept in two separate contiguous lanes so you can scan the metadata without touching the payloads. Start from `Buffer.Slots`. It records nothing about which slots are occupied: your metadata does that. If you want the buffer to track occupancy and clean up live elements for you, use Buffer.Slab from the sibling package swift-buffer-slab instead.

Use this package to give a buffer column, such as a linear, bounded-linear, ring, bounded-ring, hash-indexed or generational store, copy-on-write value semantics. Copies are cheap, and each copy can be read or mutated independently, including from concurrent tasks. Start from `Buffer.Shared<Element, B>`, and build it from the column it should own. If you need copy-on-write over a single arbitrary value rather than a store with slots, use `Ownership.Box` from swift-ownership directly.

Use this package when you need elements, copyable or not, held in linked nodes in a pooled generational store, with insertion and removal at both ends and no shifting of the other elements. Start from `Buffer<S>.Linked<N>`. Set `N` to 2 for a doubly-linked buffer or 1 for a singly-linked one. Set `S` to `Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>` when the buffer has a single owner, or to `Buffer.Shared` over that storage when copies must behave as independent values. For a list with collection semantics, use swift-list-linked. For a first-in, first-out queue, use swift-queue-linked. For contiguous elements, use swift-buffer-linear, and for a circular buffer, swift-buffer-ring. Each of these sits behind a trait of its name; `Storage` makes `Storage.Generational` a `Buffer.Protocol`.

## Laws

- `Buffer<S>.Storage<Base>.capacity` is read from the base once, in `init(base:)`, and stored; it is never re-read from the base.
- A type that conforms to both `Store.Protocol` and `Buffer<S>.Protocol` keeps `count` in step with its initialized slots: zero when fresh, one more after `initialize(at:to:)`, unchanged after a subscript write, one fewer after `move(at:)`, and `capacity` unchanged by all of these. `Seam.Ledger.violations(makeEmpty:element:)` in `Buffer Test Support` checks a conformer against these laws and returns one message per broken law, or a single precondition message when the fresh value's capacity is below two.

### Linear (trait Linear)

- The initialized elements are always the slots from zero up to `count`. `Buffer.Linear.Header.initialization` is either `.empty` or `.one` covering exactly that range, never anything else. Setting `initialization` on `Buffer.Linear` to a shape that is not a prefix traps.
- Through the generic `Store.Protocol` seam, `initialize(at:to:)` accepts only the slot equal to `count`, and `move(at:)` accepts only the last initialized slot. Any other slot traps instead of letting `count` drift. `swapAt` accepts any two initialized slots, and swapping a slot with itself changes nothing.
- `remove(at:)` and front removal keep the order of the remaining elements by shifting them down. `remove(at:)` traps when the index is not below `count`.
- When a full `Buffer.Linear` gets an `append`, its capacity doubles (from zero it becomes one), and every element moves into new storage. `reserve(minimum:)` grows the buffer only when you ask for more than it already has, and never shrinks it. `reallocate(capacity:)` can grow or shrink, and traps when asked for less than `count`. The allocator may round capacity up, so `Buffer.Linear` capacity is at least what you asked for, not exactly that.
- `Buffer.Linear.Bounded` capacity is exactly the capacity you asked for, whatever the allocator provides. When an `append` finds the buffer full, it returns the element it was given and leaves the buffer unchanged. It returns `nil` when the element was stored. Building one from an array or a builder block throws before storing anything when there are more elements than capacity.
- `clone()` on `Buffer.Linear` sizes the copy's capacity to `count`, not to the source's capacity. `clone(capacity:)` traps when the capacity is below `count`. `clone()` on `Buffer.Linear.Bounded` keeps the exact capacity. Either way the copy shares no storage with the source.
- `split(maximum:)` consumes the buffer. The prefix gets the first `maximum` elements, or all of them when there are fewer, and the remainder gets the rest, each keeping its order, and each part gets its own new storage sized to its count.
- `removeAll()` and `drain` keep capacity, and `drain` hands over elements from front to back. `removeAll(capacity: .released)` replaces the storage with an empty, zero-capacity allocation; `removeAll(capacity: .kept)` keeps it, as `removeAll()` does. `truncate(to:)` does nothing when the new count is not below `count`.
- With the `OutputSpan` entry points, `count` becomes however many elements the span holds when the closure returns or throws. If `edit` or `append(addingCapacity:initializingWith:)` throws, the elements appended before the throw stay in the buffer. `edit` covers the whole capacity, and the span in `append(addingCapacity:initializingWith:)` has exactly `addingCapacity` free slots, after the buffer has grown to make room for them.
- `Buffer.Linear.Builder` stores elements in source order. A `nil` optional, a skipped `if` and an empty block contribute nothing.

### Ring (trait Ring)

- Logical index 0 is the front, whatever the physical position of the head. `push(_:to: .back)` with `pop(from: .front)` is FIFO; `push(_:to: .front)` with `pop(from: .back)` is its mirror. The subscript, `forEach`, `drain` and `clone()` all follow logical order across a physical wrap.
- `capacity` is what the storage provides, which may exceed the requested minimum.
- `Buffer<S>.Ring` grows only when a push meets a full ring: zero capacity becomes one, otherwise capacity doubles (saturating). Growth moves the elements into new storage, with the front at physical slot 0. `reserve(minimum:)` grows only when asked for more than `capacity` and never shrinks. `compact()` does nothing on a full ring, releases the storage of an empty ring, and otherwise moves the elements into storage sized to `count`.
- `Buffer<S>.Ring.Bounded` never reallocates. A push onto a full ring returns the rejected element and leaves the ring unchanged: nothing is evicted. A successful push returns `nil`. Building a bounded ring from an array or a `Buffer<S>.Ring.Builder` block throws when there are more elements than the requested capacity, checked against the request, not the storage's rounded-up capacity.
- `initialize(at:to:)` and `move(at:)` (the `Store.Protocol` seam) work in logical slots and only at the ends: `initialize(at:to:)` only appends, at slot `count`, on a ring that is not full; `move(at:)` only at slot 0 or slot `count - 1`, on a ring that is not empty. Anything else traps. Through the seam, even `Buffer<S>.Ring` does not grow.
- `remove.all()` and `drain` keep the capacity and reset the head to physical slot 0.
- `checkpoint` records only the head and the count; `restore(to:)` writes them back without touching any element. Elements pushed at the back after the checkpoint drop out of the ring without being deinitialized. `restore(to:)` checks nothing, so after a pop or a growth since the checkpoint the restored range names slots that no longer hold those elements. Two `Buffer<S>.Ring.Checkpoint` values are equal when their counts are equal, and the one with more elements orders first.
- `clone()` copies into new storage with the same capacity and the front at physical slot 0; the copy shares nothing with the original.
- `Buffer<S>.Ring.Builder` appends its elements in the order they are written. An optional that is `nil` adds nothing, and nested blocks are joined in order by moving their elements.

### Slab (trait Slab)

- Slots are stable. Inserting, removing or updating one slot never moves an element in another slot. A removed slot can be reused.
- `insert` traps on an occupied slot. `remove`, `update`, the subscript and `peek` trap on a vacant slot. No operation overwrites an element or reads a slot that holds none.
- `vacancy()` returns the lowest-numbered vacant slot, or `nil` when every slot is occupied.
- `Buffer<S>.Slab` and `Buffer<S>.Slab.Bounded` never grow. Their capacity is the capacity of the storage allocated at creation, which is at least the requested minimum.
- The array initializers put element `i` at slot `i`. They throw instead of truncating when the array has more elements than the capacity.
- `clone()` is a deep copy with the same capacity and the same occupied slots. Changes to the copy do not affect the original, and the reverse also holds.
- Teardown deinitializes each occupied element exactly once and leaves vacant slots alone. `removeAll()` and `drain` empty the buffer. `drain` hands each element to the closure as it removes it.
- `Buffer<S>.Slab.Inline<wordCount>` has `wordCount` slots, not `wordCount` words. `isOccupied(at:)` returns `false` for a slot past that limit. `insert`, `remove`, `update` and `peek` trap on such a slot.
- `Buffer<S>.Slab.Inline<wordCount>` iterates over a snapshot of the occupied elements, in ascending slot order, taken when the iterator is made.
- `Buffer<S>.Slab.Inline<wordCount>` keeps occupancy in one place: the bitmap in its header. Its store's own initialization ledger stays empty between operations and names a slot only for the duration of a move out of it. Teardown, `removeAll()`, `drain` and every mutation read and write occupancy through the bitmap alone. All of it works in every build configuration.
- `Buffer<S>.Slab.Small<inlineCapacity>` starts inline. An insert moves it to the heap when the inline slots are full or when the slot number is `inlineCapacity` or more. The heap capacity is at least the larger of the slot number plus one and twice `inlineCapacity`. Every element keeps its slot through the move.
- After the move, `Buffer<S>.Slab.Small<inlineCapacity>` stays on the heap. An insert at a slot past the heap capacity grows the heap to at least the larger of the slot number plus one and twice the old capacity, and every element keeps its slot. Removing elements does not bring it back inline. Only `removeAll()` and `drain` return it to empty inline storage.
- In inline mode, `Buffer<S>.Slab.Small<inlineCapacity>` returns `false` from `isOccupied(at:)` for a slot of `inlineCapacity` or more. `remove` and `update` trap on such a slot.

### Slots (trait Slots)

- Every metadata entry below `capacity` always holds a value. `init(capacity:metadataInitial:)` writes `metadataInitial` into every one of them, and `fill(metadata:)` overwrites all of them without touching any payload.
- `capacity` is exactly the capacity you asked for, even if the allocator returns more memory. Metadata access, fills and `deinitialize(where:)` only cover the first `capacity` slots.
- Payload slots begin uninitialized, and the buffer never records which ones are initialized. Reading, moving or deinitializing a payload slot that holds no value is undefined.
- No payload operation changes metadata. After `move(at:)` or `deinitialize(at:)` the slot's metadata is unchanged, so the caller resets it to its "empty" value.
- `Buffer.Slots` has no deinitializer for payloads. Dropping the buffer deinitializes no element. Call `deinitialize(where:)` first, with a predicate that is true for exactly the occupied slots. It deinitializes the payload of each slot in the first `capacity` slots whose metadata satisfies the predicate, in index order, and leaves the metadata as it was.
- `fill(payload:)` initializes every payload slot in the first `capacity` slots without deinitializing what was there. It exists only for `BitwiseCopyable` payloads, where nothing is lost.
- The pointers from `withUnsafePointer` and `withUnsafeMutablePointer` address `capacity` contiguous metadata entries in slot order, and are valid only inside the closure.

### Sharing (trait Sharing)

- Copies share one backing. Reads never detach: the slot getter, `count`, `capacity`, `span`, `withSpan`, `read` and the generational `contains` leave copies sharing, even under concurrent read traffic.
- Every gated mutation (the slot setter, `initialize`, `move`, `swapAt`, `unshare`, `append`, `remove(from:)`, `reserve(minimum:)`, `reallocate`, `withMutableSpan`, both `modify` forms, and the generational `insert`, `remove`, `grow` and handle setter) detaches before it writes. If the backing is shared, it clones the column into a fresh backing. If it is already unique, it mutates in place without cloning.
- A detach copies the column as it stands, and a bounded column keeps exactly its capacity. Siblings never see each other's writes after a detach.
- The `assumingUnique:` members (`append(assumingUnique:)`, `remove(assumingUnique:)`, `withMutableSpan(assumingUnique:)`) skip the gate. Calling one on a shared backing traps in debug builds only. In release builds it writes into the shared backing and every sibling sees the write. They are lawful after `unshare()`, and on a move-only `Element`, where `Buffer.Shared` is itself move-only and therefore always unique.
- `span` borrows the backing that is current at the moment of the call. A sibling's later detaching mutation does not change it. An empty column vends an empty span.
- Teardown: when the last copy sharing a backing ends, that backing destroys its live elements exactly once. A backing created by a detach destroys its own elements independently.
- `==` compares `count` and then the elements slot by slot. Capacity is ignored. `hash(into:)` hashes `count` and then each element in slot order, so equal values hash equally whether or not they share a backing.

### Linked (trait Linked)

- Capacity is a hard ceiling counted in nodes. Inserting into a full buffer throws and leaves the count and contents unchanged. The buffer never grows by itself. The initializers trap when the requested capacity is not positive.
- Only `reserve(minimum:)` and `reserve(additional:)` grow the buffer, and capacity never shrinks. A request at or below the current capacity does nothing. Otherwise the new capacity is the largest of the request, twice the current capacity, and 4. Growth keeps every element in its order.
- In a node, `links[0]` points to the next node toward the back. When `N >= 2`, `links[1]` points to the previous node toward the front. No other link is ever set.
- With `N == 1`, `remove(from: .back)` walks from the head to find the new tail, so it takes linear time. `forEach(from: .back, _:)` traps unless `N >= 2`.
- `remove(from:)` hands the element to the caller, who then owns it and destroys it. When the buffer is torn down, it destroys each element still in it exactly once. After `removeAll`, the buffer is empty and accepts new inserts.
- Over `Buffer.Shared`, every insert, removal and growth first gives the buffer its own copy of shared storage. A copy and its original never see each other's inserts, removals or growth, including any change to `capacity`.
- `makeIterator` copies every element into an array when it is called. Later mutation of the buffer does not affect the iterator. `first` and `last` return copies.
