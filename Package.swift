// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DoneModel",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "DoneModel", targets: ["DoneModel"])
    ],
    targets: [
        .target(
            name: "DoneModel",
            path: "Done/Features/TaskList/Models"
        ),
        .testTarget(
            name: "DoneModelTests",
            dependencies: ["DoneModel"],
            path: "DoneTests/Features/TaskList"
        )
    ]
)
