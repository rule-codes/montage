extension Montage.Scenes {
    /// Collects a film's scenes in order: a scene, or a script's scenes in place.
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ scene: some Montage.Scene<House>) -> [any Montage.Scene<House>] { [scene] }

        public static func buildExpression(_ script: some Montage.Script<House>) -> [any Montage.Scene<House>] { script.scenes }

        public static func buildBlock(_ scenes: [any Montage.Scene<House>]...) -> [any Montage.Scene<House>] { scenes.flatMap { $0 } }

        public static func buildOptional(_ scenes: [any Montage.Scene<House>]?) -> [any Montage.Scene<House>] { scenes ?? [] }

        public static func buildEither(first scenes: [any Montage.Scene<House>]) -> [any Montage.Scene<House>] { scenes }

        public static func buildEither(second scenes: [any Montage.Scene<House>]) -> [any Montage.Scene<House>] { scenes }

        public static func buildArray(_ scenes: [[any Montage.Scene<House>]]) -> [any Montage.Scene<House>] { scenes.flatMap { $0 } }

        public static func buildFinalResult(_ scenes: [any Montage.Scene<House>]) -> Montage.Scenes<House> { Montage.Scenes(scenes) }
    }
}
