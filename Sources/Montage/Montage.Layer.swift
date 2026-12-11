public import Motion
public import Picture

extension Montage {
    public protocol Layer<House>: Sendable {
        associatedtype House: Montage.House

        var name: Swift.String { get }

        func span(in scenes: Timeline.Stack<any Montage.Scene<House>>) -> Range<Rational>?

        func drawing(
            look: House.Look,
            over scenes: Timeline.Stack<any Montage.Scene<House>>,
            tempo: Tempo,
            format: Motion.Format
        ) throws(Typesetting.Error) -> @Sendable (Timeline.Stack<any Montage.Layer<House>>.Moment) -> Picture
    }
}
