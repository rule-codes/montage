extension Montage {
    /// What a house brings to its montages: the look its scenes are drawn in, what one scene hands the next, and the
    /// sounds its cues name.
    public protocol House {
        /// What every scene of a film is drawn in, such as its colours and its faces.
        associatedtype Look: Sendable

        /// What a scene leaves to the one after it.
        associatedtype Handing: Sendable

        /// What a cue sounds.
        associatedtype Effect: Sendable & Hashable
    }
}
