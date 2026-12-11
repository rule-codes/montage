public import Motion_Reel

extension Montage {
    public protocol Scene<House>: Sendable {
        associatedtype House: Montage.House

        var name: Swift.String { get }

        var beats: Rational { get }

        var tempo: Tempo { get }

        func drawing(on stage: Montage.Stage<House>) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Scene<House>>.Moment) -> Picture

        func cues(on stage: Montage.Stage<House>) -> [Montage.Cue<House.Effect>]

        func handing(on stage: Montage.Stage<House>) -> House.Handing?

        var proof: Motion.Reel<Swift.String>.Proof? { get }
    }
}

extension Montage.Scene {
    public func cues(on stage: Montage.Stage<House>) -> [Montage.Cue<House.Effect>] { [] }

    public func handing(on stage: Montage.Stage<House>) -> House.Handing? { nil }

    public var proof: Motion.Reel<Swift.String>.Proof? { nil }

    public var length: Rational { tempo.instant(at: beats) }
}

extension Montage.Scene {
    public func with<Value>(_ path: WritableKeyPath<Self, Value>, _ value: Value) -> Self {
        var scene = self
        scene[keyPath: path] = value
        return scene
    }

    public func named(_ name: Swift.String) -> Montage.Changed<House> { Montage.Changed(self, name: name) }

    public func lasting(_ beats: Rational) -> Montage.Changed<House> { Montage.Changed(self, beats: beats) }

    public func hearing(_ cues: Montage.Cue<House.Effect>...) -> Montage.Changed<House> { Montage.Changed(self, added: cues) }

    public func silenced() -> Montage.Changed<House> { Montage.Changed(self, silent: true) }
}
