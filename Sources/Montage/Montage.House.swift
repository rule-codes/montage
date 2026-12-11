extension Montage {
    public protocol House {
        associatedtype Look: Sendable

        associatedtype Handing: Sendable

        associatedtype Effect: Sendable & Hashable
    }
}
