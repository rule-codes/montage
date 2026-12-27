extension Montage {
    public protocol Script<House>: Sendable {
        associatedtype House: Montage.House

        var scenes: [any Montage.Scene<House>] { get }
    }
}

extension Montage.Script {
    public func laid(on tempo: Tempo) throws(Montage.Error) -> Timeline.Stack<any Montage.Scene<House>> {
        let scenes = scenes
        var layers: [Timeline.Layer<any Montage.Scene<House>>] = []
        layers.reserveCapacity(scenes.count)
        var beat = Rational.zero
        var start = Rational.zero
        for scene in scenes {
            beat += scene.beats
            let end = tempo.instant(at: beat)
            guard start <= end else { throw .beats }
            layers.append(Timeline.Layer(scene, over: start..<end))
            start = end
        }
        return Timeline.Stack(layers)
    }
}
