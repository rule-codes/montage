extension Montage.Layers {
    /// Collects a film's layers in order.
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ layer: some Montage.Layer<House>) -> [any Montage.Layer<House>] { [layer] }

        public static func buildBlock(_ layers: [any Montage.Layer<House>]...) -> [any Montage.Layer<House>] { layers.flatMap { $0 } }

        public static func buildOptional(_ layers: [any Montage.Layer<House>]?) -> [any Montage.Layer<House>] { layers ?? [] }

        public static func buildEither(first layers: [any Montage.Layer<House>]) -> [any Montage.Layer<House>] { layers }

        public static func buildEither(second layers: [any Montage.Layer<House>]) -> [any Montage.Layer<House>] { layers }

        public static func buildArray(_ layers: [[any Montage.Layer<House>]]) -> [any Montage.Layer<House>] { layers.flatMap { $0 } }

        public static func buildFinalResult(_ layers: [any Montage.Layer<House>]) -> Montage.Layers<House> { Montage.Layers(layers) }
    }
}
