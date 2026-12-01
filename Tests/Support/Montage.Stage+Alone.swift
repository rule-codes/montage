public import Montage
public import Motion

extension Montage.Stage {
    /// The stage of `scene` in a film of it alone, or after `before`, at the scene's tempo, in `look` and `format`.
    public static func alone(
        _ scene: some Montage.Scene<House>,
        after before: (any Montage.Scene<House>)? = nil,
        look: House.Look,
        format: Motion.Format = .wide
    ) -> Self {
        let scenes: [any Montage.Scene<House>] = (before.map { [$0] } ?? []) + [scene]
        return Self(
            look: look,
            format: format,
            tempo: scene.tempo,
            scenes: Montage.Scenes(scenes).laid(on: scene.tempo).snapped(to: format.rate),
            index: Ordinal(UInt(scenes.indices.last ?? 0))
        )
    }
}
