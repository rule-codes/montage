public import Motion

extension Montage {
    public struct Edit<House: Montage.House>: Sendable {
        public let stack: Timeline.Stack<any Montage.Scene<House>>

        public init(_ script: some Montage.Script<House>, tempo: Tempo, rate: Rate) throws(Montage.Error) {
            self.stack = try script.laid(on: tempo).snapped(to: rate)
        }
    }
}

extension Montage.Edit {
    public var layers: [Timeline.Layer<any Montage.Scene<House>>] { stack.layers }

    public var span: Range<Rational>? { stack.span }

    public func scene(named name: Swift.String) -> Timeline.Layer<any Montage.Scene<House>>? {
        stack.layers.first { $0.content.name == name }
    }

    public func scene(at index: Ordinal) -> Timeline.Layer<any Montage.Scene<House>>? {
        let layers = stack.layers
        guard let index = Int(exactly: index), index >= 0, index < layers.count else { return nil }
        return layers[index]
    }

    func stages(look: House.Look, format: Motion.Format, tempo: Tempo) -> [Montage.Stage<House>] {
        zip(UInt.zero..., stack.layers).map { index, layer in
            Montage.Stage(look: look, format: format, tempo: tempo, scenes: self, index: Ordinal(index), layer: layer)
        }
    }
}
