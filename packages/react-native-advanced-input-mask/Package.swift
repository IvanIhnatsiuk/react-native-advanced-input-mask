// swift-tools-version: 6.0

// Swift Package Manager manifest, used by React Native's SwiftPM autolinking
// (React Native 0.88 and newer). CocoaPods builds use the podspec instead.
//
// SwiftPM cannot compile Swift and Objective-C++ in one target, so ios/ builds
// as two:
//
//   react_native_advanced_input_mask  (Swift)          the decorator view, its view manager and the mask listener
//   AdvancedInputMaskObjC             (Objective-C++)  the Fabric component view and the view manager export
//
// The Swift target keeps the module name CocoaPods gives the pod.
//
// The Objective-C++ target refers to two Swift classes by their symbols
// (AdvancedTextInputMaskDecoratorViewManager and AdvancedTextInputViewDecoratorView).
// Both are internal, and a Release build keeps the symbol of an internal class
// local to its module, so the app would fail to link. They are marked
// @usableFromInline, which exports the symbols and leaves the classes internal.

import PackageDescription

let reactHeaders: [Target.Dependency] = [
    .product(name: "ReactHeaders", package: "ReactNative"),
    .product(name: "ReactNativeHeaders", package: "ReactNative"),
    .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
    .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
]

let cDefines: [CSetting] = [
    .define("DEBUG", .when(configuration: .debug)),
    .define("NDEBUG", .when(configuration: .release)),
]
let cxxDefines: [CXXSetting] = [
    .define("DEBUG", .when(configuration: .debug)),
    .define("NDEBUG", .when(configuration: .release)),
    // The podspec gets this from install_modules_dependencies. Without it the
    // Fabric component view compiles to nothing.
    .define("RCT_NEW_ARCH_ENABLED", to: "1"),
]
let headerSearchPaths = ["ios", "spm-headers"]

let package = Package(
    name: "react-native-advanced-input-mask",
    platforms: [.iOS("15.1")],
    products: [
        .library(
            name: "react-native-advanced-input-mask",
            targets: ["react_native_advanced_input_mask", "AdvancedInputMaskObjC"]
        ),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        // The ForkInputMask pod, from the same repository and tag.
        .package(url: "https://github.com/IvanIhnatsiuk/input-mask-ios.git", exact: "7.3.3"),
    ],
    targets: [
        // The Swift package of the fork calls its module InputMask; the pod, and
        // the sources here, call it ForkInputMask. This target re-exports it
        // under that name.
        .target(
            name: "ForkInputMask",
            dependencies: [.product(name: "InputMask", package: "input-mask-ios")],
            path: "spm-support/ForkInputMask"
        ),
        .target(
            name: "react_native_advanced_input_mask",
            dependencies: ["ForkInputMask"] + reactHeaders,
            path: ".",
            sources: [
                "ios/AdvancedInputMaskDelegateWrapper.swift",
                "ios/AdvancedTextInputMaskDecoratorView.swift",
                "ios/AdvancedTextInputMaskDecoratorViewManager.swift",
                "ios/NotifyingAdvancedTexInputMaskListener.swift",
                "ios/extentions/AffinityCalculationStrategy.swift",
                "ios/extentions/Notations.swift",
                "spm-support/Imports.swift",
            ],
            swiftSettings: [
                // The podspec sets this when RCT_NEW_ARCH_ENABLED=1.
                .define("ADVANCE_INPUT_MASK_NEW_ARCH_ENABLED"),
            ]
        ),
        .target(
            name: "AdvancedInputMaskObjC",
            dependencies: ["react_native_advanced_input_mask"] + reactHeaders,
            path: ".",
            sources: [
                "ios/AdvancedtextInputMaskDecoratorView.mm",
                "ios/MaskedTextInputManager.mm",
            ],
            publicHeadersPath: "spm-headers/public",
            cSettings: cDefines + headerSearchPaths.map { .headerSearchPath($0) },
            cxxSettings: cxxDefines + headerSearchPaths.map { .headerSearchPath($0) }
        ),
    ],
    swiftLanguageModes: [.v5],
    cxxLanguageStandard: .cxx20
)
