// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import PackageDescription

let package = Package(
    name: "swift-publicsuffix",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "PublicSuffix", targets: ["PublicSuffix"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.4.0")
    ],
    targets: [
        .target(name: "PublicSuffix"),
        .testTarget(
            name: "PublicSuffixTests",
            dependencies: ["PublicSuffix"]
        )
    ]
)
