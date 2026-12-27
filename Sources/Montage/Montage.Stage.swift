public import Motion

extension Montage {
    public struct Stage<House: Montage.House>: Sendable {
        public var look: House.Look
        public var format: Motion.Format
        public var tempo: Tempo

        public let scenes: Montage.Edit<House>

        public private(set) var index: Ordinal

        public private(set) var layer: Timeline.Layer<any Montage.Scene<House>>
    }
}

extension Montage.Stage {
    public init(
        look: House.Look,
        format: Motion.Format,
        tempo: Tempo,
        scenes: Montage.Edit<House>,
        index: Ordinal
    ) throws(Montage.Error) {
        guard let layer = scenes.scene(at: index) else { throw .index }
        self.init(look: look, format: format, tempo: tempo, scenes: scenes, index: index, layer: layer)
    }
}

extension Montage.Stage {
    public var scene: any Montage.Scene<House> { layer.content }

    public var rate: Rate { format.rate }

    public var start: Integer { rate.index(at: layer.lifetime.lowerBound) }

    public func moment(_ frame: Ordinal) -> Timeline.Stack<any Montage.Scene<House>>.Moment {
        Timeline.Stack.Moment(content: scene, age: rate.centre(of: Integer(UInt(bitPattern: Int(bitPattern: frame)))), lifetime: layer.lifetime)
    }

    public func frame<Content>(of moment: Timeline.Stack<Content>.Moment) -> Integer {
        rate.index(at: moment.lifetime.lowerBound + moment.age)
    }

    public func instant<Content>(of moment: Timeline.Stack<Content>.Moment) -> Rational {
        scene.tempo.instant(at: tempo.position(at: moment.age))
    }

    public func second(_ instant: Rational) -> Rational {
        layer.lifetime.lowerBound + tempo.instant(at: scene.tempo.position(at: instant))
    }

    public var handed: House.Handing? {
        let index = index.predecessor.saturating()
        guard self.index > .zero, let layer = scenes.scene(at: index) else { return nil }
        var before = self
        before.index = index
        before.layer = layer
        return before.scene.handing(on: before)
    }
}
