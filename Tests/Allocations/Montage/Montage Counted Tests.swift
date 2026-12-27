#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Montage
    import Motion
    import Rational
    import Signal
    import Testing

    extension Allocations {
        enum Counted {
            static func tempo(_ beats: Integer) -> Tempo {
                do throws(Rate.Error) {
                    return try Tempo(minute: beats)
                } catch {
                    preconditionFailure("The tests state a tempo above zero")
                }
            }

            enum House: Montage.House {
                typealias Look = Swift.String
                typealias Handing = Swift.String
                typealias Effect = Swift.String
            }

            typealias Moment = Timeline.Stack<any Montage.Scene<House>>.Moment

            struct Scene: Montage.Scene {
                typealias House = Counted.House

                var name: Swift.String
                var beats: Rational
                var tempo = Counted.tempo(120)

                func drawing(on stage: Montage.Stage<House>) throws(Typesetting.Error) -> @Sendable (Moment) -> Picture {
                    { _ in [] }
                }
            }

            struct Layer: Montage.Layer {
                typealias House = Counted.House

                var name = "over"

                func span(in scenes: Montage.Edit<House>) -> Range<Rational>? { scenes.span }

                func drawing(
                    look: Swift.String,
                    over scenes: Montage.Edit<House>,
                    tempo: Tempo,
                    format: Motion.Format
                ) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Layer<House>>.Moment) -> Picture {
                    { _ in [] }
                }
            }

            struct Film: Montage.Film {
                var format: Motion.Format { Motion.Format(width: 4, height: 4, rate: .thirty) }
                var tempo: Tempo { Counted.tempo(128) }

                var body: some Montage.Script<House> {
                    Scene(name: "a", beats: 1)
                    Scene(name: "b", beats: 2)
                }
            }
        }

        @Test
        func `Montage film and stage calls`() throws {
            let film = Counted.Film()
            let scenes = try film.scenes
            let stage = try film.stage(Ordinal(UInt(1)), of: scenes, look: "ink")
            let moment = stage.moment(Ordinal(UInt(2)))
            let format = film.format
            let tempo = film.tempo
            let one: Rational = 1
            Self.record("Montage.Film.cues(look:)", expected: 335) { do throws(Montage.Error) { Benchmark.consume(try film.cues(look: "ink")) } catch { Benchmark.consume(error) } }
            Self.record("Montage.Film.cut(look:over:staging:)", expected: 666) { do throws(Montage.Error) { Benchmark.consume(try film.cut(look: "ink")) } catch { Benchmark.consume(error) } }
            Self.record("Montage.Film.layers", expected: 0) { Benchmark.consume(film.layers) }
            Self.record("Montage.Film.scenes", expected: 311) { do throws(Montage.Error) { Benchmark.consume(try film.scenes) } catch { Benchmark.consume(error) } }
            Self.record("Montage.Film.stage(_:of:look:)", expected: 11) {
                do throws(Montage.Error) { Benchmark.consume(try film.stage(Ordinal(UInt(0)), of: scenes, look: "ink")) } catch { Benchmark.consume(error) }
            }
            Self.record("Montage.Stage.init(look:format:tempo:scenes:index:)", expected: 0) {
                do throws(Montage.Error) {
                    Benchmark.consume(
                        try Montage.Stage<Counted.House>(look: "ink", format: format, tempo: tempo, scenes: scenes, index: Ordinal(UInt(0)))
                    )
                } catch { Benchmark.consume(error) }
            }
            Self.record("Montage.Stage.layer", expected: 0) { Benchmark.consume(stage.layer) }
            Self.record("Montage.Stage.scene", expected: 0) { Benchmark.consume(stage.scene) }
            Self.record("Montage.Stage.rate", expected: 0) { Benchmark.consume(stage.rate) }
            Self.record("Montage.Stage.start", expected: 12) { Benchmark.consume(stage.start) }
            Self.record("Montage.Stage.handed", expected: 0) { Benchmark.consume(stage.handed) }
            Self.record("Montage.Stage.moment(_:)", expected: 37) { Benchmark.consume(stage.moment(Ordinal(UInt(2)))) }
            Self.record("Montage.Stage.frame(of:)", expected: 35) { Benchmark.consume(stage.frame(of: moment)) }
            Self.record("Montage.Stage.instant(of:)", expected: 36) { Benchmark.consume(stage.instant(of: moment)) }
            Self.record("Montage.Stage.second(_:)", expected: 44) { Benchmark.consume(stage.second(one)) }
            Self.record("Montage.Edit.init(_:tempo:rate:)", expected: 311) {
                do throws(Montage.Error) { Benchmark.consume(try Montage.Edit(film.body, tempo: tempo, rate: format.rate)) } catch { Benchmark.consume(error) }
            }
            Self.record("Montage.Edit.layers", expected: 0) { Benchmark.consume(scenes.layers) }
            Self.record("Montage.Edit.span", expected: 5) { Benchmark.consume(scenes.span) }
            Self.record("Montage.Edit.scene(at:)", expected: 0) { Benchmark.consume(scenes.scene(at: Ordinal(UInt(1)))) }
            Self.record("Montage.Edit.scene(named:)", expected: 2) { Benchmark.consume(scenes.scene(named: "b")) }
        }

        @Test
        func `Montage scene calls`() throws {
            let film = Counted.Film()
            let stage = try film.stage(Ordinal(UInt(1)), of: film.scenes, look: "ink")
            let scene = Counted.Scene(name: "a", beats: 1)
            let changed = scene.named("x")
            let one: Rational = 1
            let cue = Montage.Cue("a", at: .zero, gain: 1)
            let cues = [cue, cue]
            let script = Montage.Scenes<Counted.House> {
                scene
                scene
            }
            Self.record("Montage.Scene.cues(on:)", expected: 0) { Benchmark.consume(scene.cues(on: stage)) }
            Self.record("Montage.Scene.handing(on:)", expected: 0) { Benchmark.consume(scene.handing(on: stage)) }
            Self.record("Montage.Scene.proof", expected: 0) { Benchmark.consume(scene.proof) }
            Self.record("Montage.Scene.length", expected: 11) { Benchmark.consume(scene.length) }
            Self.record("Montage.Scene.named(_:)", expected: 1) { Benchmark.consume(scene.named("x")) }
            Self.record("Montage.Scene.lasting(_:)", expected: 1) { Benchmark.consume(scene.lasting(one)) }
            Self.record("Montage.Scene.silenced()", expected: 1) { Benchmark.consume(scene.silenced()) }
            Self.record("Montage.Scene.with(_:_:)", expected: 0) { Benchmark.consume(scene.with(\.name, "y")) }
            Self.record("Montage.Scene.hearing(_:)", expected: 2) { Benchmark.consume(scene.hearing(cue)) }
            Self.record("Montage.Changed.cues(on:)", expected: 0) { Benchmark.consume(changed.cues(on: stage)) }
            Self.record("Montage.Changed.drawing(on:)", expected: 1) { do throws(Typesetting.Error) { Benchmark.consume(try changed.drawing(on: stage)) } catch { Benchmark.consume(error) } }
            Self.record("Montage.Changed.handing(on:)", expected: 0) { Benchmark.consume(changed.handing(on: stage)) }
            Self.record("Montage.Changed.proof", expected: 0) { Benchmark.consume(changed.proof) }
            Self.record("Montage.Changed.tempo", expected: 0) { Benchmark.consume(changed.tempo) }
            Self.record("Montage.Script.laid(on:)", expected: 61) { do throws(Montage.Error) { Benchmark.consume(try script.laid(on: Counted.tempo(120))) } catch { Benchmark.consume(error) } }
            Self.record("Montage.Scenes.init()", expected: 0) { Benchmark.consume(Montage.Scenes<Counted.House>()) }
            Self.record("Montage.Scenes.init(_: some Montage.Scene<House>)", expected: 2) {
                Benchmark.consume(Montage.Scenes<Counted.House>(scene))
            }
            Self.record("Montage.Scenes.init(_: () -> Montage.Scenes<House>)", expected: 8) {
                Benchmark.consume(
                    Montage.Scenes<Counted.House> {
                        scene
                        scene
                    }
                )
            }
            Self.record("Montage.Cue.init(_:at:gain:pan:)", expected: 1) {
                Benchmark.consume(Montage.Cue("a", at: .zero, gain: 1, pan: .middle))
            }
            Self.record("Montage.Cue.shifted(by:)", expected: 9) { Benchmark.consume(cue.shifted(by: one)) }
            Self.record("Array.shifted(by:)", expected: 21) { Benchmark.consume(cues.shifted(by: one)) }
        }

        @Test
        func `Montage builder calls`() {
            typealias Layers = Montage.Layers<Counted.House>.Builder
            typealias Scenes = Montage.Scenes<Counted.House>.Builder
            let layer = Counted.Layer()
            let layers = Montage.Layers<Counted.House> {
                layer
                layer
            }
            let scene = Counted.Scene(name: "a", beats: 1)
            let scenes = Montage.Scenes<Counted.House> {
                scene
                scene
            }
            let script = scenes
            let nestedLayers = [layers, layers]
            let nestedScenes = [scenes, scenes]
            Self.record("Montage.Layers.Builder.buildExpression(_:)", expected: 1) { Benchmark.consume(Layers.buildExpression(layer)) }
            Self.record("Montage.Layers.Builder.buildBlock(_:)", expected: 4) { Benchmark.consume(Layers.buildBlock(layers, layers)) }
            Self.record("Montage.Layers.Builder.buildOptional(_:)", expected: 0) { Benchmark.consume(Layers.buildOptional(layers)) }
            Self.record("Montage.Layers.Builder.buildEither(first:)", expected: 0) { Benchmark.consume(Layers.buildEither(first: layers)) }
            Self.record("Montage.Layers.Builder.buildEither(second:)", expected: 0) { Benchmark.consume(Layers.buildEither(second: layers)) }
            Self.record("Montage.Layers.Builder.buildArray(_:)", expected: 3) { Benchmark.consume(Layers.buildArray(nestedLayers)) }
            Self.record("Montage.Layers.init()", expected: 0) { Benchmark.consume(Montage.Layers<Counted.House>()) }
            Self.record("Montage.Layers.init(_: some Montage.Layer<House>)", expected: 1) {
                Benchmark.consume(Montage.Layers<Counted.House>(layer))
            }
            Self.record("Montage.Layers.init(_: () -> Montage.Layers<House>)", expected: 6) {
                Benchmark.consume(
                    Montage.Layers<Counted.House> {
                        layer
                        layer
                    }
                )
            }
            Self.record("Montage.Scenes.Builder.buildExpression(_: some Montage.Scene<House>)", expected: 2) { Benchmark.consume(Scenes.buildExpression(scene)) }
            Self.record("Montage.Scenes.Builder.buildExpression(_: some Montage.Script<House>)", expected: 0) { Benchmark.consume(Scenes.buildExpression(script)) }
            Self.record("Montage.Scenes.Builder.buildBlock(_:)", expected: 4) { Benchmark.consume(Scenes.buildBlock(scenes, scenes)) }
            Self.record("Montage.Scenes.Builder.buildOptional(_:)", expected: 0) { Benchmark.consume(Scenes.buildOptional(scenes)) }
            Self.record("Montage.Scenes.Builder.buildEither(first:)", expected: 0) { Benchmark.consume(Scenes.buildEither(first: scenes)) }
            Self.record("Montage.Scenes.Builder.buildEither(second:)", expected: 0) { Benchmark.consume(Scenes.buildEither(second: scenes)) }
            Self.record("Montage.Scenes.Builder.buildArray(_:)", expected: 3) { Benchmark.consume(Scenes.buildArray(nestedScenes)) }
        }

        @Test
        func `Montage bus calls`() {
            let cue = Montage.Cue("a", at: .zero, gain: 1)
            let cues = [cue, cue]
            let rate: Rate
            let click: Signal<Float>
            do throws(Rate.Error) { rate = try Rate(Integer(1000)) } catch {
                Issue.record(error)
                return
            }
            do throws(Signal<Float>.Error) { click = try Signal<Float>(rate: rate, channels: [[1, 1]]) } catch {
                Issue.record(error)
                return
            }
            var bus = Signal<Float>.Bus(rate: rate, count: 10)
            Self.record("Signal.Bus.lay(_:sounding:)", expected: 46) {
                bus.lay(cues) { _, _ in click }
            }
        }
    }
#endif
