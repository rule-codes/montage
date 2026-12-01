public import Motion_Reel

extension Montage {
    /// A scene of a montage: how many beats it lasts, what it looks like on its stage, what is heard in it and what it
    /// hands the scene after it. A scene keeps its own time in seconds at its own tempo; a film at another tempo plays
    /// it faster or slower.
    public protocol Scene<House>: Sendable {
        associatedtype House: Montage.House

        /// The scene's name in its film, by which the film's cut names it.
        var name: Swift.String { get }

        /// How long the scene lasts, in beats of its film's tempo.
        var beats: Rational { get }

        /// The tempo the scene's own instants are written at.
        var tempo: Tempo { get }

        /// What draws the scene on `stage`: everything set once, and the picture of each moment of the scene in its
        /// film's stack of scenes. `stage.instant(of:)` is the moment in the scene's own time, and `stage.frame(of:)`
        /// the film's frame it is drawn on.
        func drawing(on stage: Montage.Stage<House>) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Scene<House>>.Moment) -> Picture

        /// What is heard in the scene, at instants of its own time.
        func cues(on stage: Montage.Stage<House>) -> [Montage.Cue<House.Effect>]

        /// What the scene leaves to the one after it; nil for nothing.
        func handing(on stage: Montage.Stage<House>) -> House.Handing?

        /// What to print of the scene, counted in its own frames; nil for an overview.
        var proof: Motion.Reel<Swift.String>.Proof? { get }
    }
}

extension Montage.Scene {
    public func cues(on stage: Montage.Stage<House>) -> [Montage.Cue<House.Effect>] { [] }

    public func handing(on stage: Montage.Stage<House>) -> House.Handing? { nil }

    public var proof: Motion.Reel<Swift.String>.Proof? { nil }

    /// The scene's length in its own seconds.
    public var length: Rational { tempo.instant(at: beats) }
}

extension Montage.Scene {
    /// This scene with one of its values set.
    public func with<Value>(_ path: WritableKeyPath<Self, Value>, _ value: Value) -> Self {
        var scene = self
        scene[keyPath: path] = value
        return scene
    }

    /// This scene under `name`, where a film shows two of a kind.
    public func named(_ name: Swift.String) -> Montage.Changed<House> { Montage.Changed(self, name: name) }

    /// This scene lasting `beats`.
    public func lasting(_ beats: Rational) -> Montage.Changed<House> { Montage.Changed(self, beats: beats) }

    /// This scene with `cues` heard in it beside its own.
    public func hearing(_ cues: Montage.Cue<House.Effect>...) -> Montage.Changed<House> { Montage.Changed(self, added: cues) }

    /// This scene without its own sounds.
    public func silenced() -> Montage.Changed<House> { Montage.Changed(self, silent: true) }
}
