extension Montage.Scenes {
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ scene: some Montage.Scene<House>) -> [any Montage.Scene<House>] { [scene] }

        public static func buildExpression(_ script: some Montage.Script<House>) -> [any Montage.Scene<House>] { script.scenes }

        public static func buildBlock(_ scenes: [any Montage.Scene<House>]...) -> [any Montage.Scene<House>] { joined(scenes) }

        public static func buildOptional(_ scenes: [any Montage.Scene<House>]?) -> [any Montage.Scene<House>] { scenes ?? [] }

        public static func buildEither(first scenes: [any Montage.Scene<House>]) -> [any Montage.Scene<House>] { scenes }

        public static func buildEither(second scenes: [any Montage.Scene<House>]) -> [any Montage.Scene<House>] { scenes }

        public static func buildArray(_ scenes: [[any Montage.Scene<House>]]) -> [any Montage.Scene<House>] { joined(scenes) }

        public static func buildFinalResult(_ scenes: [any Montage.Scene<House>]) -> Montage.Scenes<House> { Montage.Scenes(scenes) }

        static func joined(_ parts: [[any Montage.Scene<House>]]) -> [any Montage.Scene<House>] {
            var joined: [any Montage.Scene<House>] = []
            joined.reserveCapacity(parts.reduce(0) { $0 + $1.count })
            for part in parts {
                joined.append(contentsOf: part)
            }
            return joined
        }
    }
}
