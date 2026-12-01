public import Motion
public import Picture

extension Montage {
    /// Something laid over a film's scenes for a span of it.
    public protocol Layer<House>: Sendable {
        associatedtype House: Montage.House

        /// The layer's name, by which the film's cut names it.
        var name: Swift.String { get }

        /// The seconds of the film the layer is drawn over, given its scenes laid; nil where the film has no place
        /// for it.
        func span(in scenes: Timeline.Stack<any Montage.Scene<House>>) -> Range<Rational>?

        /// What draws the layer over the film's scenes laid on `tempo` at `format`: everything set once, and the
        /// picture of each moment of the layer, its age counted from the start of its span.
        func drawing(
            look: House.Look,
            over scenes: Timeline.Stack<any Montage.Scene<House>>,
            tempo: Tempo,
            format: Motion.Format
        ) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Layer<House>>.Moment) -> Picture
    }
}
