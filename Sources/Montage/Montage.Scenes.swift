extension Montage {
    public struct Scenes<House: Montage.House>: Montage.Script {
        public var scenes: [any Montage.Scene<House>]

        public init() {
            self.scenes = []
        }

        public init(_ scene: some Montage.Scene<House>) {
            self.scenes = [scene]
        }

        public init(@Montage.Scenes<House>.Builder _ scenes: () -> Montage.Scenes<House>) {
            self = scenes()
        }
    }
}
