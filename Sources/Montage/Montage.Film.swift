public import Motion_Reel

extension Montage {
    /// A film cut on a tempo: a type whose `body` declares its scenes in order, with the layers laid over them and the
    /// beat it is cut to.
    public protocol Film<House>: Film::Film.`Protocol`, Sendable {
        associatedtype House: Montage.House
        associatedtype Body: Montage.Script<House>

        /// The film's beat.
        var tempo: Tempo { get }

        /// The film's scenes, in order.
        @Montage.Scenes<House>.Builder var body: Body { get }

        /// What lies over the scenes.
        @Montage.Layers<House>.Builder var layers: Montage.Layers<House> { get }
    }
}

extension Montage.Film {
    public var layers: Montage.Layers<House> { Montage.Layers() }

    /// The film's scenes laid end to end on its tempo, each cut on whole frames of its format.
    public var scenes: Timeline.Stack<any Montage.Scene<House>> {
        body.laid(on: tempo).snapped(to: format.rate)
    }

    /// The stage of the scene at `index` of `scenes`, in `look`.
    public func stage(_ index: Ordinal, of scenes: Timeline.Stack<any Montage.Scene<House>>, look: House.Look) -> Montage.Stage<House> {
        Montage.Stage(look: look, format: format, tempo: tempo, scenes: scenes, index: index)
    }
}

extension Montage.Film {
    /// What is heard in the film in `look`: each scene's cues on its stage, scene by scene, each at its second of the
    /// film.
    public func cues(look: House.Look) -> [Montage.Cue<House.Effect>] {
        let scenes = scenes
        return scenes.layers.indices.flatMap { index in
            let stage = self.stage(Ordinal(UInt(index)), of: scenes, look: look)
            return stage.scene.cues(on: stage).map { cue in
                var cue = cue
                cue.instant = stage.second(cue.instant)
                return cue
            }
        }
    }
}

extension Montage.Film {
    /// The film in `look` over `ground`, as a cut: its scenes the parts, each named by its name and drawn from the
    /// moments of `scenes`, and its layers over their spans, each drawn from the moments of its own; every picture is
    /// passed through `staging`. The proofs are each scene's by its name and an overview of each layer's frames by the
    /// layer's name. A layer the film has no place for is left out.
    public func cut(
        look: House.Look,
        over ground: Picture::Picture.Color = .black,
        staging: @escaping @Sendable (Picture::Picture) -> Picture::Picture = { $0 }
    ) -> Film::Film.Cut<Swift.String> {
        let scenes = scenes
        let (format, tempo) = (format, tempo)
        let parts = scenes.layers.indices.map { index in
            let laid = scenes.layers[index]
            let stage = Montage.Stage(look: look, format: format, tempo: tempo, scenes: scenes, index: Ordinal(UInt(index)))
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
