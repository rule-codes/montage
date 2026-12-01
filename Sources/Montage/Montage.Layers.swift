extension Montage {
    /// Layers in the order they are laid.
    public struct Layers<House: Montage.House>: Sendable {
        public var layers: [any Montage.Layer<House>]

        public init(_ layers: [any Montage.Layer<House>] = []) {
            self.layers = layers
        }
    }
}
