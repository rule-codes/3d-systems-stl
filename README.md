# 3d-systems-stl

Not affiliated with or endorsed by 3D Systems.

STL, the triangle format of 3D printing, read and written in its text and binary forms.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/3d-systems-stl", branch: "main")`
- `.product(name: "3D Systems STL", package: "3d-systems-stl")`
- `.product(name: "3D Systems STL Mesh", package: "3d-systems-stl")`, which needs `traits: ["Mesh"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `3D Systems STL` (library)
- `3D Systems STL Mesh` (library)

## Traits

- `Mesh`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### _D_Systems_STL

- `3DSystems.STL` (struct)
- `3DSystems.STL.Error` (enum)
- `3DSystems.STL.Facet` (struct)
- `3DSystems.STL.Header` (struct)
- `3DSystems.STL.Layout` (struct)
