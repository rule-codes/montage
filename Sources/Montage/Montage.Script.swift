extension Montage {
    /// What a film shows: scenes in order.
    public protocol Script<House>: Sendable {
        associatedtype House: Montage.House

        var scenes: [any Montage.Scene<House>] { get }
    }
}

extension Montage.Script {
    /// The scenes laid end to end on `tempo`: each from the instant of the beats before it to the instant of those and
    /// its own, exact. A scene of no beats lives over no time.
    public func laid(on tempo: Tempo) -> Timeline.Stack<any Montage.Scene<House>> {
        var cuts: [Rational] = [.zero]
        var beat = Rational.zero
        for scene in scenes {
            beat += scene.beats
            cuts.append(tempo.instant(at: beat))
        }
        do throws(Timeline.Stack<any Montage.Scene<House>>.Error) {
            return try Timeline.Stack.sequence(scenes, cuts: cuts)
        } catch {
            preconditionFailure("a scene lasts no fewer than no beats")
        }
    }
}
