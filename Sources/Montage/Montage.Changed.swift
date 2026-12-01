public import Motion_Reel

extension Montage {
    /// A scene with its name, length or sounds changed; everything else is the scene's own.
    public struct Changed<House: Montage.House>: Montage.Scene {
        public let scene: any Montage.Scene<House>
        public let name: Swift.String
        public let beats: Rational
        let added: [Montage.Cue<House.Effect>]
        let silent: Bool

        init(
            _ scene: some Montage.Scene<House>,
            name: Swift.String? = nil,
            beats: Rational? = nil,
            added: [Montage.Cue<House.Effect>] = [],
            silent: Bool = false
        ) {
            self.scene = scene
            self.name = name ?? scene.name
            self.beats = beats ?? scene.beats
            self.added = added
            self.silent = silent
        }
    }
}

extension Montage.Changed {
    public var tempo: Tempo { scene.tempo }

    public var proof: Motion.Reel<Swift.String>.Proof? { scene.proof }

    public func drawing(on stage: Montage.Stage<House>) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Scene<House>>.Moment) -> Picture {
        try scene.drawing(on: stage)
    }

    public func handing(on stage: Montage.Stage<House>) -> House.Handing? { scene.handing(on: stage) }

    public func cues(on stage: Montage.Stage<House>) -> [Montage.Cue<House.Effect>] {
        (silent ? [] : scene.cues(on: stage)) + added
    }
}
