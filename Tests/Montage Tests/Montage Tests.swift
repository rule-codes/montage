import Film
import Montage
import Montage_Test_Support
import Picture
import Signal
import Tempo
import Testing
import Timeline

@Suite
struct `Montage Tests` {
    enum House: Montage.House {
        typealias Look = Swift.String
        typealias Handing = Swift.String
        typealias Effect = Swift.String
    }

    typealias Moment = Timeline.Stack<any Montage.Scene<House>>.Moment

    struct Bar: Montage.Scene {
        typealias House = `Montage Tests`.House

        var name: Swift.String
        var beats: Rational
        var tempo = Tempo.minute(120)

        func drawing(on stage: Montage.Stage<House>) throws(Typesetting.Error) -> @Sendable (Moment) -> Picture {
            { moment in `Montage Tests`.bar(stage.frame(of: moment), stage.instant(of: moment)) }
        }

        func cues(on stage: Montage.Stage<House>) -> [Montage.Cue<Swift.String>] { [Montage.Cue(name, at: .zero, gain: 1)] }

        func handing(on stage: Montage.Stage<House>) -> Swift.String? { name + " in " + stage.look }
    }

    struct Over: Montage.Layer {
        typealias House = `Montage Tests`.House

        var name = "over"
        var from: Swift.String

        func span(in scenes: Montage.Edit<House>) -> Range<Rational>? {
            guard let first = scenes.layers.first(where: { $0.content.name == from }), let end = scenes.span?.upperBound else { return nil }
            return first.lifetime.lowerBound..<end
        }

        func drawing(
            look: Swift.String,
            over scenes: Montage.Edit<House>,
            tempo: Tempo,
            format: Motion.Format
        ) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Layer<House>>.Moment) -> Picture {
            { moment in `Montage Tests`.bar(.zero, moment.lifetime.lowerBound + moment.age) }
        }
    }

    struct Show: Montage.Film {
        var format: Motion.Format { Motion.Format(width: 4, height: 4, rate: .thirty) }
        var tempo: Tempo { Tempo.minute(128) }
        var short = false

        var body: some Montage.Script<House> {
            Bar(name: "a", beats: 1)
            Bar(name: "b", beats: 2)
            if !short {
                Montage.Scenes(Bar(name: "c", beats: 3))
            }
        }

        var layers: Montage.Layers<House> {
            Over(from: "b")
        }
    }

    static func bar(_ frame: Ordinal, _ instant: Rational) -> Picture {
        let width = Double(Int(bitPattern: frame))
        let height = Double(instant) * 100
        return [.fill(Picture.Plane.Path(Picture.Plane.Rectangle(llx: 0, lly: 0, urx: .quantized(width), ury: .quantized(height))), .solid(.black))]
    }

    static func ratio(_ numerator: Int, _ denominator: Int) -> Rational {
        do throws(Rational.Error) {
            return try Rational(numerator: numerator, denominator: denominator)
        } catch {
            return .zero
        }
    }

    static func stage(_ index: Ordinal, of film: Show = Show()) -> Montage.Stage<House> {
        film.stage(index, of: film.scenes, look: "ink")
    }

    @Test
    func `scenes are laid end to end on the beat, exact`() {
        let laid = Show().body.laid(on: Tempo.minute(128))
        #expect(laid.layers.map(\.content.name) == ["a", "b", "c"])
        #expect(laid.layers.map(\.lifetime) == [Rational.zero..<Self.ratio(15, 32), Self.ratio(15, 32)..<Self.ratio(45, 32), Self.ratio(45, 32)..<Self.ratio(90, 32)])
    }

    @Test
    func `a film's scenes are cut on whole frames, the nearest to each beat`() {
        let cut = Show().cut(look: "ink")
        let reel = cut.reel
        #expect(reel.parts.map(\.key) == ["a", "b", "c"])
        #expect(reel.parts.map(\.frames) == [14, 28, 42])
        #expect(cut.cuts == [Self.ratio(14, 30), Self.ratio(42, 30)])
        #expect(Show().scenes.span == Rational.zero..<Self.ratio(84, 30))
    }

    @Test
    func `a scene of no beats lives over no time and shows no frames`() {
        struct Gap: Montage.Film {
            var format: Motion.Format { Motion.Format(width: 4, height: 4, rate: .thirty) }
            var tempo: Tempo { Tempo.minute(120) }
            var body: some Montage.Script<House> {
                Bar(name: "a", beats: 1)
                Bar(name: "none", beats: 1).lasting(.zero)
                Bar(name: "b", beats: 1)
            }
        }
        #expect(Gap().cut(look: "ink").reel.parts.map(\.frames) == [15, 0, 15])
    }

    @Test
    func `a scene of fewer than no beats stops the script`() async {
        await #expect(processExitsWith: .failure) {
            struct Back: Montage.Film {
                var format: Motion.Format { Motion.Format(width: 4, height: 4, rate: .thirty) }
                var tempo: Tempo { Tempo.minute(120) }
                var body: some Montage.Script<House> {
                    Bar(name: "a", beats: 1)
                    Bar(name: "back", beats: -1)
                }
            }
            _ = Back().scenes
        }
    }

    @Test
    func `a scene draws each of its frames on the film's frame, at the frame's centre in its own time`() throws {
        let reel = Show().cut(look: "ink").reel
        let faster = Self.ratio(128, 120)
        #expect(try reel.picture(at: 0) == Self.bar(0, Self.ratio(1, 60) * faster))
        #expect(try reel.picture(at: 14).elements.first == Self.bar(14, Self.ratio(1, 60) * faster).elements.first)
        #expect(try reel.picture(at: 20).elements.first == Self.bar(20, Self.ratio(13, 60) * faster).elements.first)
    }

    @Test
    func `the stage gives a scene its first frame, its frames and its own time`() {
        let stage = Self.stage(1)
        #expect(stage.scene.name == "b")
        #expect(stage.start == 14)
        let moment = Moment(content: stage.scene, age: Rate.thirty.centre(of: 3), lifetime: stage.layer.lifetime)
        #expect(stage.frame(of: moment) == 17)
        #expect(stage.instant(of: moment) == Rate.thirty.centre(of: 3) * Self.ratio(128, 120))
    }

    @Test
    func `a scene at another tempo than its film's is played faster or slower`() {
        let stage = Self.stage(2)
        let end = Moment(content: stage.scene, age: stage.layer.duration, lifetime: stage.layer.lifetime)
        #expect(stage.instant(of: end) == Self.ratio(42, 30) * Self.ratio(128, 120))
        #expect(stage.second(.zero) == stage.layer.lifetime.lowerBound)
        #expect(stage.second(stage.scene.length) == stage.layer.lifetime.lowerBound + Tempo.minute(128).instant(at: 3))
    }

    @Test
    func `a scene is handed what the scene before it leaves, and the first nothing`() {
        #expect(Self.stage(0).handed == nil)
        #expect(Self.stage(1).handed == "a in ink")
        #expect(Self.stage(2).handed == "b in ink")
    }

    @Test
    func `a layer is laid over its span and drawn at the film's instant`() throws {
        let cut = Show().cut(look: "ink")
        #expect(cut.layers.layers.map(\.content.key) == ["over"])
        #expect(cut.layers.layers.map(\.lifetime) == [Self.ratio(14, 30)..<Self.ratio(84, 30)])
        let picture = try cut.reel.picture(at: 20)
        #expect(picture.elements.last == Self.bar(.zero, Rate.thirty.centre(of: 20)).elements.first)
        #expect(cut.proofs.reel["over"] == .overview(of: cut.reel.positions(ofLayer: "over")))
    }

    @Test
    func `a layer the film has no place for is left out`() {
        let cut = Show(short: true).cut(look: "ink")
        #expect(cut.reel.parts.map(\.key) == ["a", "b"])
        #expect(cut.layers.layers.map(\.lifetime) == [Self.ratio(14, 30)..<Self.ratio(42, 30)])
        struct Missing: Montage.Film {
            var format: Motion.Format { .wide }
            var tempo: Tempo { Tempo.minute(120) }
            var body: some Montage.Script<House> { Bar(name: "a", beats: 1) }
            var layers: Montage.Layers<House> { Over(from: "x") }
        }
        #expect(Missing().cut(look: "ink").layers.layers.isEmpty)
    }

    @Test
    func `a changed scene keeps what is not changed`() {
        let stage = Self.stage(0)
        let bar = Bar(name: "a", beats: 1)
        #expect(bar.named("z").name == "z")
        #expect(bar.named("z").beats == 1)
        #expect(bar.lasting(4).beats == 4)
        #expect(bar.lasting(4).name == "a")
        #expect(bar.cues(on: stage).map(\.effect) == ["a"])
        #expect(bar.silenced().cues(on: stage).isEmpty)
        #expect(bar.hearing(Montage.Cue("x", at: 1, gain: 0.5)).cues(on: stage).map(\.effect) == ["a", "x"])
        #expect(bar.silenced().hearing(Montage.Cue("x", at: 1, gain: 0.5)).cues(on: stage).map(\.effect) == ["x"])
        #expect(bar.named("z").handing(on: stage) == "a in ink")
        #expect(bar.with(\.beats, 3).beats == 3)
    }

    @Test
    func `cues shift by an instant`() {
        let cues = [Montage.Cue("a", at: 1, gain: 1), Montage.Cue("b", at: 2, gain: 1, pan: -1)]
        #expect(cues.shifted(by: 1).map(\.instant) == [2, 3])
        #expect(cues.shifted(by: 1)[1].pan == -1)
    }

    @Test
    func `a stage of a scene alone, or after another, is set at the scene's tempo`() {
        let alone = Montage.Stage.alone(Bar(name: "b", beats: 2), look: "ink")
        #expect(alone.scene.name == "b")
        #expect(alone.index == 0)
        #expect(alone.handed == nil)
        #expect(alone.tempo == Tempo.minute(120))
        let after = Montage.Stage.alone(Bar(name: "b", beats: 2), after: Bar(name: "a", beats: 1), look: "ink")
        #expect(after.index == 1)
        #expect(after.scene.name == "b")
        #expect(after.handed == "a in ink")
    }

    @Test
    func `a film's scenes are found by name, the first of a name`() {
        let scenes = Show().scenes
        #expect(scenes.scene(named: "b")?.lifetime == Self.ratio(14, 30)..<Self.ratio(42, 30))
        #expect(scenes.scene(named: "x") == nil)
    }

    @Test
    func `a film's cues are each scene's, at their seconds of the film`() {
        let cues = Show().cues(look: "ink")
        #expect(cues.map(\.effect) == ["a", "b", "c"])
        #expect(cues.map(\.instant) == [.zero, Self.ratio(14, 30), Self.ratio(42, 30)])
    }

    static func click(_ index: Ordinal, _ cue: Montage.Cue<Swift.String>) throws(Signal<Float>.Error) -> Signal<Float> {
        try Signal(rate: .thirty, channels: [[1]])
    }

    @Test
    func `a film's cues are laid on a bus, each sound from its second at its gain and pan`() throws {
        var bus = Signal<Float>.Bus(rate: .thirty, count: 84)
        var cues = Show().cues(look: "ink") + [Montage.Cue("late", at: 3, gain: 1), Montage.Cue("early", at: -1, gain: 1)]
        cues[1].gain = 0.5
        cues[2].pan = 1
        try bus.lay(cues, sounding: Self.click)
        let laid = bus.signal()
        let (left, right) = try (laid.channel(0), laid.channel(1))
        #expect(left.count == 84)
        #expect(abs(left[0] - 1) < 1e-6 && abs(right[0] - 1) < 1e-6)
        #expect(abs(left[14] - 0.5) < 1e-6 && abs(right[14] - 0.5) < 1e-6)
        #expect(abs(left[42]) < 1e-6 && abs(right[42] - Float(2).squareRoot()) < 1e-6)
        let heard: Set<Int> = [0, 14, 42]
        #expect(left.indices.filter { !heard.contains($0) }.allSatisfy { left[$0] == 0 && right[$0] == 0 })
    }

    @Test
    func `a sound that is not made stops the laying`() {
        struct Unmade: Swift.Error {}
        var bus = Signal<Float>.Bus(rate: .thirty, count: 10)
        #expect(throws: Unmade.self) {
            try bus.lay([Montage.Cue("a", at: .zero, gain: 1)]) { (_: Ordinal, _: Montage.Cue<Swift.String>) throws(Unmade) -> Signal<Float> in
                throw Unmade()
            }
        }
    }
}

extension `Montage Tests` {
    struct Plain: Montage.Scene {
        typealias House = `Montage Tests`.House

        var name: Swift.String
        var beats: Rational
        var tempo = Tempo.minute(120)
        var proven: Ordinal = 0

        func drawing(on stage: Montage.Stage<House>) throws(Typesetting.Error) -> @Sendable (Moment) -> Picture {
            { moment in `Montage Tests`.bar(stage.frame(of: moment), stage.instant(of: moment)) }
        }

        var proof: Motion.Reel<Swift.String>.Proof? { .overview(of: [proven]) }
    }

    struct Branching: Montage.Film {
        var format: Motion.Format { Motion.Format(width: 4, height: 4, rate: .thirty) }
        var tempo: Tempo { Tempo.minute(120) }
        var first: Bool
        var extra: Bool

        var body: some Montage.Script<House> {
            if first {
                Plain(name: "first", beats: 1)
            } else {
                Plain(name: "second", beats: 1)
            }
            for index in 0..<2 {
                Plain(name: "looped \(index)", beats: 1)
            }
        }

        var layers: Montage.Layers<House> {
            if first {
                Over(name: "one", from: "first")
            } else {
                Over(name: "other", from: "second")
            }
            if extra {
                Over(name: "extra", from: "looped 0")
            }
            for index in 0..<2 {
                Over(name: "each \(index)", from: "looped \(index)")
            }
        }
    }

    @Test
    func `a script and its layers may choose and repeat`() {
        let chosen = Branching(first: true, extra: true)
        #expect(chosen.scenes.layers.map(\.content.name) == ["first", "looped 0", "looped 1"])
        #expect(chosen.layers.layers.map(\.name) == ["one", "extra", "each 0", "each 1"])
        let otherwise = Branching(first: false, extra: false)
        #expect(otherwise.scenes.layers.map(\.content.name) == ["second", "looped 0", "looped 1"])
        #expect(otherwise.layers.layers.map(\.name) == ["other", "each 0", "each 1"])
    }

    @Test
    func `scenes and layers can be built apart from a film`() {
        let scenes = Montage.Scenes<House> {
            Plain(name: "a", beats: 1)
            Plain(name: "b", beats: 1)
        }
        let layers = Montage.Layers<House> {
            Over(name: "one", from: "a")
        }
        #expect(scenes.scenes.map(\.name) == ["a", "b"])
        #expect(layers.layers.map(\.name) == ["one"])
    }

    @Test
    func `a scene that says nothing about sound or what it leaves has no cues and hands nothing on`() {
        let stage = Self.stage(0)
        let plain = Plain(name: "a", beats: 1)
        #expect(plain.cues(on: stage).isEmpty)
        #expect(plain.handing(on: stage) == nil)
    }

    @Test
    func `a changed scene keeps the tempo and the drawing of the scene`() throws {
        let stage = Self.stage(0)
        let changed = Plain(name: "a", beats: 1).named("z")
        #expect(changed.tempo == Tempo.minute(120))
        let moment = Moment(content: stage.scene, age: Rate.thirty.centre(of: 1), lifetime: stage.layer.lifetime)
        let drawn = try changed.drawing(on: stage)(moment)
        #expect(drawn == (try Plain(name: "a", beats: 1).drawing(on: stage)(moment)))
    }

    @Test
    func `a scene's proof is the cut's proof for its part`() {
        let cut = Branching(first: true, extra: false).cut(look: "ink")
        #expect(cut.proofs.parts["first"] == .overview(of: [0]))
    }

    @Test
    func `the first of two scenes of one name gives the part its proof`() {
        struct Twice: Montage.Film {
            var format: Motion.Format { Motion.Format(width: 4, height: 4, rate: .thirty) }
            var tempo: Tempo { Tempo.minute(120) }
            var body: some Montage.Script<House> {
                Plain(name: "a", beats: 1, proven: 0)
                Plain(name: "a", beats: 1, proven: 1)
            }
        }
        #expect(Twice().cut(look: "ink").proofs.parts["a"] == .overview(of: [0]))
    }
}
