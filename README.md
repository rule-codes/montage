# montage

Use this package to cut a film on a tempo: scenes of so many beats, layers over them, and the hand-over from one scene to the next.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/montage", branch: "main")`
- `.product(name: "Montage", package: "montage")`
- `.product(name: "Montage Test Support", package: "montage")`

## Products

- `Montage` (library)
- `Montage Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Montage

- `Montage` (enum)
- `Montage.Changed` (struct)
- `Montage.Cue` (struct)
- `Montage.Edit` (struct)
- `Montage.Film` (protocol)
- `Montage.House` (protocol)
- `Montage.Layer` (protocol)
- `Montage.Layers` (struct)
- `Montage.Layers.Builder` (enum)
- `Montage.Scene` (protocol)
- `Montage.Scenes` (struct)
- `Montage.Scenes.Builder` (enum)
- `Montage.Script` (protocol)
- `Montage.Stage` (struct)
