public import Motion

extension Montage {
    /// Where a scene is set: its house's look, its film's format and tempo, the film's scenes laid on that tempo and
    /// cut on whole frames, and which of them the scene is.
    public struct Stage<House: Montage.House>: Sendable {
        public var look: House.Look
        public var format: Motion.Format
        public var tempo: Tempo

        /// The film's scenes, each over its lifetime in seconds from the film's start, its ends on whole frames.
        public var scenes: Timeline.Stack<any Montage.Scene<House>>

        /// The scene's place in `scenes`.
        public var index: Ordinal

        public init(look: House.Look, format: Motion.Format, tempo: Tempo, scenes: Timeline.Stack<any Montage.Scene<House>>, index: Ordinal) {
            self.look = look
            self.format = format
            self.tempo = tempo
            self.scenes = scenes
            self.index = index
        }
    }
}

extension Montage.Stage {
    /// The scene, over its lifetime in the film.
    public var layer: Timeline.Layer<any Montage.Scene<House>> { scenes.layers[Int(bitPattern: index)] }

    /// The scene set on this stage.
    public var scene: any Montage.Scene<House> { layer.content }

    /// The frames of the film a second.
    public var rate: Rate { format.rate }

    /// The scene's first frame in the film.
    public var start: Ordinal { Self.ordinal(rate.index(at: layer.lifetime.lowerBound)) }

    /// The moment at the centre of the scene's own `frame`, counted from its first.
    public func moment(_ frame: Ordinal) -> Timeline.Stack<any Montage.Scene<House>>.Moment {
        Timeline.Stack.Moment(content: scene, age: rate.centre(of: Integer(Int(bitPattern: frame))), lifetime: layer.lifetime)
    }

    /// The film's frame a moment of the scene is drawn on: the one its instant in the film falls in.
    public func frame(of moment: Timeline.Stack<any Montage.Scene<House>>.Moment) -> Ordinal {
        Self.ordinal(rate.index(at: moment.lifetime.lowerBound + moment.age))
    }

    /// A moment of the scene in the scene's own seconds: its age in the film, as many of the scene's beats as of the
    /// film's.
    public func instant(of moment: Timeline.Stack<any Montage.Scene<House>>.Moment) -> Rational {
        scene.tempo.instant(at: tempo.position(at: moment.age))
    }

    /// The second of the film at `instant` of the scene's own time.
    public func second(_ instant: Rational) -> Rational {
        layer.lifetime.lowerBound + tempo.instant(at: scene.tempo.position(at: instant))
    }

    /// What the scene before leaves; nil for the first scene.
    public var handed: House.Handing? {
        guard index > .zero else { return nil }
        var before = self
        before.index = index.predecessor.saturating()
        return before.scene.handing(on: before)
    }

    static func ordinal(_ index: Integer) -> Ordinal {
        guard let index = index.exactly(UInt.self) else { preconditionFailure("a scene starts at or after its film's first frame") }
        return Ordinal(index)
    }
}
