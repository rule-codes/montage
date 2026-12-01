extension Timeline.Stack {
    /// The first scene named `name`, over its lifetime in the film; nil where the film has none.
    public func scene<House: Montage.House>(named name: Swift.String) -> Timeline.Layer<Content>? where Content == any Montage.Scene<House> {
        layers.first { $0.content.name == name }
    }
}
