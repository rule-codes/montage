extension Montage.Layers {
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ layer: some Montage.Layer<House>) -> Montage.Layers<House> { Montage.Layers(layer) }

        public static func buildBlock(_ parts: Montage.Layers<House>...) -> Montage.Layers<House> { joined(parts) }

        public static func buildOptional(_ part: Montage.Layers<House>?) -> Montage.Layers<House> { part ?? Montage.Layers() }

        public static func buildEither(first part: Montage.Layers<House>) -> Montage.Layers<House> { part }

        public static func buildEither(second part: Montage.Layers<House>) -> Montage.Layers<House> { part }

        public static func buildArray(_ parts: [Montage.Layers<House>]) -> Montage.Layers<House> { joined(parts) }

        static func joined(_ parts: [Montage.Layers<House>]) -> Montage.Layers<House> {
            var joined = Montage.Layers<House>()
            joined.layers.reserveCapacity(parts.reduce(0) { $0 + $1.layers.count })
            for part in parts {
                joined.layers.append(contentsOf: part.layers)
            }
            return joined
        }
    }
}
