extension Montage.Layers {
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ layer: some Montage.Layer<House>) -> [any Montage.Layer<House>] { [layer] }

        public static func buildBlock(_ layers: [any Montage.Layer<House>]...) -> [any Montage.Layer<House>] { joined(layers) }

        public static func buildOptional(_ layers: [any Montage.Layer<House>]?) -> [any Montage.Layer<House>] { layers ?? [] }

        public static func buildEither(first layers: [any Montage.Layer<House>]) -> [any Montage.Layer<House>] { layers }

        public static func buildEither(second layers: [any Montage.Layer<House>]) -> [any Montage.Layer<House>] { layers }

        public static func buildArray(_ layers: [[any Montage.Layer<House>]]) -> [any Montage.Layer<House>] { joined(layers) }

        public static func buildFinalResult(_ layers: [any Montage.Layer<House>]) -> Montage.Layers<House> { Montage.Layers(layers) }

        static func joined(_ parts: [[any Montage.Layer<House>]]) -> [any Montage.Layer<House>] {
            var joined: [any Montage.Layer<House>] = []
            joined.reserveCapacity(parts.reduce(0) { $0 + $1.count })
            for part in parts {
                joined.append(contentsOf: part)
            }
            return joined
        }
    }
}
