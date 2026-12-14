extension Montage {
    public struct Layers<House: Montage.House>: Sendable {
        public var layers: [any Montage.Layer<House>]

        public init() {
            self.layers = []
        }

        public init(_ layer: some Montage.Layer<House>) {
            self.layers = [layer]
        }

        public init(@Montage.Layers<House>.Builder _ layers: () -> Montage.Layers<House>) {
            self = layers()
        }
    }
}
