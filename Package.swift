// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "BowtieSwiftJSON",
  dependencies: [
    .package(url: "https://github.com/ThorFuchs/Swift-JSON.git", from: "1.14.0")
  ],
  targets: [
    .executableTarget(
      name: "BowtieSwiftJSON",
      dependencies: [
        .product(name: "JSON", package: "Swift-JSON"),
        .product(name: "JSONSchema", package: "Swift-JSON"),
      ]
    )
  ]
)
