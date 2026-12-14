public import Montage
public import Motion

extension Montage.Stage {
    public static func alone(
        _ scene: some Montage.Scene<House>,
        after before: (any Montage.Scene<House>)? = nil,
        look: House.Look,
        format: Motion.Format = .wide
    ) -> Self {
        var script = Montage.Scenes<House>()
        if let before {
            script.scenes.append(before)
        }
        script.scenes.append(scene)
        return Self(
            look: look,
            format: format,
            tempo: scene.tempo,
            scenes: Montage.Edit(script, tempo: scene.tempo, rate: format.rate),
            index: Ordinal(UInt(script.scenes.indices.last ?? 0))
        )
    }
}
