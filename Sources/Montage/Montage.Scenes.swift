extension Montage {
    /// Scenes in order, as one script.
    public struct Scenes<House: Montage.House>: Montage.Script {
        public var scenes: [any Montage.Scene<House>]

        public init(_ scenes: [any Montage.Scene<House>] = []) {
            self.scenes = scenes
        }
    }
}
