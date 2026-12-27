public import Motion_Reel

extension Montage {
    public protocol Film<House>: Film::Film.`Protocol`, Sendable {
        associatedtype House: Montage.House
        associatedtype Body: Montage.Script<House>

        var tempo: Tempo { get }

        @Montage.Scenes<House>.Builder var body: Body { get }

        @Montage.Layers<House>.Builder var layers: Montage.Layers<House> { get }
    }
}

extension Montage.Film {
    public var layers: Montage.Layers<House> { Montage.Layers() }

    public var scenes: Montage.Edit<House> {
        get throws(Montage.Error) { try Montage.Edit(body, tempo: tempo, rate: format.rate) }
    }

    public func stage(_ index: Ordinal, of scenes: Montage.Edit<House>, look: House.Look) throws(Montage.Error) -> Montage.Stage<House> {
        try Montage.Stage(look: look, format: format, tempo: tempo, scenes: scenes, index: index)
    }
}

extension Montage.Film {
    public func cues(look: House.Look) throws(Montage.Error) -> [Montage.Cue<House.Effect>] {
        try scenes.stages(look: look, format: format, tempo: tempo).flatMap { stage in
            stage.scene.cues(on: stage).map { cue in
                var cue = cue
                cue.instant = stage.second(cue.instant)
                return cue
            }
        }
    }
}

extension Montage.Film {
    public func cut(
        look: House.Look,
        over ground: Picture::Picture.Color = .black,
        staging: @escaping @Sendable (Picture::Picture) -> Picture::Picture = { $0 }
    ) throws(Montage.Error) -> Film::Film.Cut<Swift.String> {
        let scenes = try scenes
        let (format, tempo) = (format, tempo)
        let parts = scenes.stages(look: look, format: format, tempo: tempo).map { stage in
            let laid = stage.layer
            let drawing = Film::Film.Cut<Swift.String>.Drawing(laid.content.name) { () throws(Typesetting.Error) in
                let drawing = try laid.content.drawing(on: stage)
                return { frame in staging(drawing(stage.moment(frame.position))) }
            }
            return Timeline.Layer(drawing, over: laid.lifetime)
        }
        let layers = self.layers.layers.compactMap { layer -> Timeline.Layer<Film::Film.Cut<Swift.String>.Drawing>? in
            guard let span = layer.span(in: scenes) else { return nil }
            let drawing = Film::Film.Cut<Swift.String>.Drawing(layer.name) { () throws(Typesetting.Error) in
                let drawing = try layer.drawing(look: look, over: scenes, tempo: tempo, format: format)
                return { frame in
                    staging(drawing(Timeline.Stack<any Montage.Layer<House>>.Moment(content: layer, age: frame.time - span.lowerBound, lifetime: span)))
                }
            }
            return Timeline.Layer(drawing, over: span)
        }
        let proofs = Dictionary(
            scenes.layers.compactMap { laid in laid.content.proof.map { (laid.content.name, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
        var cut = Film::Film.Cut(
            format,
            over: ground,
            parts: Timeline.Stack(parts),
            layers: Timeline.Stack(layers),
            proofs: Film::Film.Cut<Swift.String>.Proofs(parts: proofs)
        )
        let reel = cut.reel
        for layer in layers where cut.proofs.reel[layer.content.key] == nil {
            cut.proofs.reel[layer.content.key] = .overview(of: reel.positions(ofLayer: layer.content.key))
        }
        return cut
    }
}
