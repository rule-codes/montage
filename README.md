# montage

Use this package to cut a film on a tempo: scenes of so many beats, layers over them, and the hand-over from one scene to the next.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/montage", branch: "main")`
- `.product(name: "Montage", package: "montage")`
- `.product(name: "Montage Test Support", package: "montage")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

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
- `Montage.Error` (enum)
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
