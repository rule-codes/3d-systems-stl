// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "3d-systems-stl",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "3D Systems STL", targets: ["3D Systems STL"]),
        .library(name: "3D Systems STL Mesh", targets: ["3D Systems STL Mesh"]),
    ],
    traits: [
        .trait(name: "Mesh", description: "3D Systems STL Mesh: a document from a mesh over points, and a mesh from a document")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/3d-systems-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/mesh", branch: "main"),
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/polygon", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
    ],
    targets: [
        .target(
            name: "3D Systems STL",
            dependencies: [
                .product(name: "3D Systems", package: "3d-systems-publications"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Point", package: "point"),
                .product(name: "Vector", package: "vector"),
            ]
        ),
        .target(
            name: "3D Systems STL Mesh",
            dependencies: [
                .target(name: "3D Systems STL"),
                .product(name: "Mesh", package: "mesh", condition: .when(traits: ["Mesh"])),
                .product(name: "Point", package: "point", condition: .when(traits: ["Mesh"])),
                .product(name: "Polygon", package: "polygon", condition: .when(traits: ["Mesh"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Mesh"])),
            ]
        ),
        .testTarget(
            name: "3D Systems STL Tests",
            dependencies: [
                .target(name: "3D Systems STL"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Point", package: "point"),
                .product(name: "Vector", package: "vector"),
            ]
        ),
        .testTarget(
            name: "3D Systems STL Mesh Tests",
            dependencies: [
                .target(name: "3D Systems STL"),
                .target(name: "3D Systems STL Mesh"),
                .product(name: "Mesh", package: "mesh", condition: .when(traits: ["Mesh"])),
                .product(name: "Point", package: "point", condition: .when(traits: ["Mesh"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Mesh"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
