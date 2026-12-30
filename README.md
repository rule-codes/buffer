# buffer

Use this package when you are building a container on top of a Store.Protocol conformer and need the vocabulary every buffer shares: a typed capacity, a count of initialized elements, a wrapper that owns the store, and a borrowed view over contiguous elements.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/buffer", branch: "main")`
- `.product(name: "Buffer", package: "buffer")`
- `.product(name: "Buffer Test Support", package: "buffer")`
- `.product(name: "Buffer Linear", package: "buffer")`, which needs `traits: ["Linear"]` on the `.package` line
- `.product(name: "Buffer Ring", package: "buffer")`, which needs `traits: ["Ring"]` on the `.package` line
- `.product(name: "Buffer Slab", package: "buffer")`, which needs `traits: ["Slab"]` on the `.package` line
- `.product(name: "Buffer Slots", package: "buffer")`, which needs `traits: ["Slots"]` on the `.package` line
- `.product(name: "Buffer Linked", package: "buffer")`, which needs `traits: ["Linked"]` on the `.package` line
- `.product(name: "Buffer Sharing", package: "buffer")`, which needs `traits: ["Sharing"]` on the `.package` line
- `.product(name: "Buffer Storage", package: "buffer")`, which needs `traits: ["Storage"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Buffer` (library)
- `Buffer Test Support` (library)
- `Buffer Linear` (library)
- `Buffer Ring` (library)
- `Buffer Slab` (library)
- `Buffer Slots` (library)
- `Buffer Linked` (library)
- `Buffer Sharing` (library)
- `Buffer Storage` (library)

## Traits

- `Linear`
- `Ring`
- `Slab`
- `Slots`
- `Storage`
- `Sharing`
- `Linked`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Buffer

- `Buffer` (enum)
- `Buffer.Capacity` (struct)
- `Buffer.Position` (typealias)
- `Buffer.Protocol` (typealias)
- `Buffer.Retention` (typealias)
- `Buffer.Slice` (struct)
- `Buffer.Storage` (struct)

### Buffer_Linear

- `Buffer.Linear` (struct)
- `Buffer.Linear.Bounded` (struct)
- `Buffer.Linear.Bounded.Element` (typealias)
- `Buffer.Linear.Bounded.Error` (enum)
- `Buffer.Linear.Bounded.IterableIterator` (typealias)
- `Buffer.Linear.Bounded.Scalar` (struct)
- `Buffer.Linear.Bounded.Scalar.ScalarElement` (typealias)
- `Buffer.Linear.Bounded.Scalar.ScalarFailure` (typealias)
- `Buffer.Linear.Bounded.SequenceableIterator` (typealias)
- `Buffer.Linear.Builder` (enum)
- `Buffer.Linear.Element` (typealias)
- `Buffer.Linear.Header` (struct)
- `Buffer.Linear.IterableIterator` (typealias)
- `Buffer.Linear.Scalar` (struct)
- `Buffer.Linear.Scalar.ScalarElement` (typealias)
- `Buffer.Linear.Scalar.ScalarFailure` (typealias)
- `Buffer.Linear.SequenceableIterator` (typealias)
- `Buffer.Linear.Split` (struct)

### Buffer_Linked

- `Buffer.Linked` (struct)
- `Buffer.Linked.Error` (enum)
- `Buffer.Node` (struct)

### Buffer_Ring

- `Buffer.Ring` (struct)
- `Buffer.Ring.Bounded` (struct)
- `Buffer.Ring.Bounded.Element` (typealias)
- `Buffer.Ring.Bounded.Error` (enum)
- `Buffer.Ring.Builder` (enum)
- `Buffer.Ring.Checkpoint` (struct)
- `Buffer.Ring.Element` (typealias)
- `Buffer.Ring.Scalar` (struct)
- `Buffer.Ring.Scalar.ScalarElement` (typealias)
- `Buffer.Ring.Scalar.ScalarFailure` (typealias)
- `Buffer.Ring.SequenceableIterator` (typealias)

### Buffer_Sharing

- `Buffer.Shared` (typealias)

### Buffer_Slab

- `Buffer.Slab` (struct)
- `Buffer.Slab.Bounded` (struct)
- `Buffer.Slab.Bounded.Error` (typealias)
- `Buffer.Slab.Error` (enum)
- `Buffer.Slab.Inline` (struct)
- `Buffer.Slab.Inline.Error` (typealias)
- `Buffer.Slab.Inline.IterableIterator` (typealias)
- `Buffer.Slab.Small` (struct)
- `Buffer.Slab.Small.Error` (typealias)

### Buffer_Slots

- `Buffer.Slots` (struct)
- `Buffer.Slots.Error` (enum)
- `Buffer.Slots.Header` (struct)

### Buffer_Test_Support

- `DoublyLinked` (typealias)
- `DoublyLinkedShared` (typealias)
- `Model` (enum)
- `Model.Census` (class)
- `Model.Element` (enum)
- `Model.Element.Tracked` (struct)
- `Model.Random` (struct)
- `Model.Verdict` (struct)
- `Seam` (enum)
- `Seam.Ledger` (enum)
- `SinglyLinked` (typealias)
- `SinglyLinkedShared` (typealias)
