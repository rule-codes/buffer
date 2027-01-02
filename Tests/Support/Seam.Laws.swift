public import Buffer

extension Seam {

    public enum Laws {}
}

extension Seam.Laws {

    public static func occupancy<B: Buffer.`Protocol` & ~Copyable & ~Escapable>(
        _ buffer: borrowing B,
        from slot: Index<B.Element>
    ) -> Bool {
        let found = buffer.occupied(from: slot)
        return buffer.isEmpty == (buffer.count == .zero)
            && found >= slot
            && buffer.occupied(from: found) == found
    }
}
