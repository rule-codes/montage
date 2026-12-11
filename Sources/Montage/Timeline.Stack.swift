extension Timeline.Stack {
    public func scene<House: Montage.House>(named name: Swift.String) -> Timeline.Layer<Content>? where Content == any Montage.Scene<House> {
        layers.first { $0.content.name == name }
    }
}
