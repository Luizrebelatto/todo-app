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
            path: "Done/Features/Tasks",
            exclude: [
                "Create/Views",
                "Edit/Views",
                "List/Views"
            ],
            sources: [
                "List/Models/TaskItem.swift",
                "List/ViewModels/TaskListViewModel.swift",
                "Create/ViewModels/CreateTaskViewModel.swift",
                "Edit/ViewModels/EditTaskViewModel.swift"
            ]
        ),
        .testTarget(
            name: "DoneModelTests",
            dependencies: ["DoneModel"],
            path: "DoneTests/Features/Tasks"
        )
    ]
)
