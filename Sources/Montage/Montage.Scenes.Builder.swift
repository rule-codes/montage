extension Montage.Scenes {
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ scene: some Montage.Scene<House>) -> Montage.Scenes<House> { Montage.Scenes(scene) }

        public static func buildExpression(_ script: some Montage.Script<House>) -> Montage.Scenes<House> {
            var scenes = Montage.Scenes<House>()
            scenes.scenes = script.scenes
            return scenes
        }

        public static func buildBlock(_ parts: Montage.Scenes<House>...) -> Montage.Scenes<House> { joined(parts) }

        public static func buildOptional(_ part: Montage.Scenes<House>?) -> Montage.Scenes<House> { part ?? Montage.Scenes() }

        public static func buildEither(first part: Montage.Scenes<House>) -> Montage.Scenes<House> { part }

        public static func buildEither(second part: Montage.Scenes<House>) -> Montage.Scenes<House> { part }

        public static func buildArray(_ parts: [Montage.Scenes<House>]) -> Montage.Scenes<House> { joined(parts) }

        static func joined(_ parts: [Montage.Scenes<House>]) -> Montage.Scenes<House> {
            var joined = Montage.Scenes<House>()
            joined.scenes.reserveCapacity(parts.reduce(0) { $0 + $1.scenes.count })
            for part in parts {
                joined.scenes.append(contentsOf: part.scenes)
            }
            return joined
        }
    }
}
