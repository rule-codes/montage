public import Numeric
public import Signal

extension Montage {
    public struct Cue<Effect: Sendable & Hashable>: Sendable, Hashable {
        public var instant: Rational
        public var effect: Effect

        public var gain: Signal<Double>.Gain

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
    public func shifted(by instant: Rational) -> Self {
        var cue = self
        cue.instant += instant
        return cue
    }
}

extension Array {
    public func shifted<Effect>(by instant: Rational) -> Self where Element == Montage.Cue<Effect> {
        map { $0.shifted(by: instant) }
    }
}
