public import Signal

extension Signal.Bus {
    public mutating func lay<Effect, Failure: Swift.Error>(
        _ cues: [Montage.Cue<Effect>],
        sounding sound: (Ordinal, Montage.Cue<Effect>) throws(Failure) -> Signal<Sample>
    ) throws(Failure) {
        for (index, cue) in cues.enumerated() {
            lay(try sound(Ordinal(UInt(index)), cue), at: cue.instant, gain: Signal<Sample>.Gain(cue.gain), pan: Signal<Sample>.Pan(cue.pan))
        }
    }
}
