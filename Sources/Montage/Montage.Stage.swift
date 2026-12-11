public import Motion

extension Montage {
    public struct Stage<House: Montage.House>: Sendable {
        public var look: House.Look
        public var format: Motion.Format
        public var tempo: Tempo

        public var scenes: Timeline.Stack<any Montage.Scene<House>>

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
    public var layer: Timeline.Layer<any Montage.Scene<House>> { scenes.layers[Int(bitPattern: index)] }

    public var scene: any Montage.Scene<House> { layer.content }

    public var rate: Rate { format.rate }

    public var start: Ordinal { Self.ordinal(rate.index(at: layer.lifetime.lowerBound)) }

    public func moment(_ frame: Ordinal) -> Timeline.Stack<any Montage.Scene<House>>.Moment {
        Timeline.Stack.Moment(content: scene, age: rate.centre(of: Integer(Int(bitPattern: frame))), lifetime: layer.lifetime)
    }

    public func frame(of moment: Timeline.Stack<any Montage.Scene<House>>.Moment) -> Ordinal {
        Self.ordinal(rate.index(at: moment.lifetime.lowerBound + moment.age))
    }

    public func instant(of moment: Timeline.Stack<any Montage.Scene<House>>.Moment) -> Rational {
        scene.tempo.instant(at: tempo.position(at: moment.age))
    }

    public func second(_ instant: Rational) -> Rational {
        layer.lifetime.lowerBound + tempo.instant(at: scene.tempo.position(at: instant))
    }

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
