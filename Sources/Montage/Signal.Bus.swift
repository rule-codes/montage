public import Signal

extension Signal.Bus {
    /// Lays each of `cues` on the bus: the sound `sound` makes of it, given its place among `cues`, from its instant in
    /// seconds, at its gain and placed by its pan, as `lay(_:at:gain:pan:)` does.
    public mutating func lay<Effect, Failure: Swift.Error>(
        _ cues: [Montage.Cue<Effect>],
        sounding sound: (Ordinal, Montage.Cue<Effect>) throws(Failure) -> Signal<Sample>
    ) throws(Failure) {
        for (index, cue) in cues.enumerated() {
            lay(try sound(Ordinal(UInt(index)), cue), at: cue.instant, gain: Signal<Sample>.Gain(cue.gain), pan: Signal<Sample>.Pan(cue.pan))
        }
    }
}
