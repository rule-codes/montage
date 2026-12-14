public import Motion

extension Montage {
    public struct Edit<House: Montage.House>: Sendable {
        public let stack: Timeline.Stack<any Montage.Scene<House>>

        public init(_ script: some Montage.Script<House>, tempo: Tempo, rate: Rate) {
            self.stack = script.laid(on: tempo).snapped(to: rate)
        }
    }
}

extension Montage.Edit {
    public var layers: [Timeline.Layer<any Montage.Scene<House>>] { stack.layers }

    public var span: Range<Rational>? { stack.span }

    public func scene(named name: Swift.String) -> Timeline.Layer<any Montage.Scene<House>>? {
        stack.layers.first { $0.content.name == name }
    }
}
