public import Numeric
public import Signal

extension Montage {
    /// A sound of a scene: an effect at an instant of the scene's own time, how loud and where.
    public struct Cue<Effect: Sendable & Hashable>: Sendable, Hashable {
        public var instant: Rational
        public var effect: Effect

        /// The cue's gain, a factor of its effect's own level.
        public var gain: Signal<Double>.Gain

        /// Where it is heard, from -1, all left, through 0, the middle, to 1, all right.
        public var pan: Signal<Double>.Pan

        public init(_ effect: Effect, at instant: Rational, gain: Signal<Double>.Gain, pan: Signal<Double>.Pan = .middle) {
            self.instant = instant
            self.effect = effect
            self.gain = gain
            self.pan = pan
        }
    }
}

extension Montage.Cue {
    /// This cue `instant` later.
    public func shifted(by instant: Rational) -> Self {
        var cue = self
        cue.instant += instant
        return cue
    }
}

extension Array {
    /// These cues `instant` later.
    public func shifted<Effect>(by instant: Rational) -> Self where Element == Montage.Cue<Effect> {
        map { $0.shifted(by: instant) }
    }
}
