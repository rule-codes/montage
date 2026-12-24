extension Montage {
    public protocol Script<House>: Sendable {
        associatedtype House: Montage.House

        var scenes: [any Montage.Scene<House>] { get }
    }
}

extension Montage.Script {
    public func laid(on tempo: Tempo) -> Timeline.Stack<any Montage.Scene<House>> {
        var cuts: [Rational] = [.zero]
        var beat = Rational.zero
        for scene in scenes {
            beat += scene.beats
            cuts.append(tempo.instant(at: beat))
        }
        do throws(Timeline.Stack<any Montage.Scene<House>>.Error) {
            return try Timeline.Stack.sequence(scenes, cuts: Timeline.Series(ordered: cuts))
        } catch {
            preconditionFailure("a scene lasts no fewer than no beats")
        }
    }
}
