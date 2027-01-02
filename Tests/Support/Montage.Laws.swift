public import Montage

extension Montage {
    public enum Laws {}
}

extension Montage.Laws {
    public static func laid<House: Montage.House>(_ script: some Montage.Script<House>, on tempo: Tempo) throws(Montage.Error) -> Bool {
        let stack = try script.laid(on: tempo)
        guard stack.layers.map(\.content.name) == script.scenes.map(\.name) else { return false }
        var end = Rational.zero
        for layer in stack.layers {
            guard layer.lifetime.lowerBound == end else { return false }
            end = layer.lifetime.upperBound
        }
        return true
    }

    public static func edits<Film: Montage.Film>(_ film: Film) throws(Montage.Error) -> Bool {
        try film.scenes.layers.map(\.content.name) == film.body.scenes.map(\.name)
    }

    public static func redraws<House: Montage.House>(
        _ scene: some Montage.Scene<House>,
        on stage: Montage.Stage<House>,
        at frame: Ordinal
    ) throws(Typesetting.Error) -> Bool {
        let first = try scene.drawing(on: stage)
        let second = try scene.drawing(on: stage)
        return first(stage.moment(frame)) == second(stage.moment(frame))
    }

    public static func redraws<House: Montage.House>(
        _ layer: some Montage.Layer<House>,
        look: House.Look,
        over scenes: Montage.Edit<House>,
        tempo: Tempo,
        format: Motion.Format,
        at age: Rational
    ) throws(Typesetting.Error) -> Bool {
        guard let span = layer.span(in: scenes) else { return true }
        let moment = Timeline.Stack<any Montage.Layer<House>>.Moment(content: layer, age: age, lifetime: span)
        let first = try layer.drawing(look: look, over: scenes, tempo: tempo, format: format)
        let second = try layer.drawing(look: look, over: scenes, tempo: tempo, format: format)
        return first(moment) == second(moment)
    }
}
