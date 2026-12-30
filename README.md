# swift-metrics

A fork of [apple/swift-metrics](https://github.com/apple/swift-metrics) 2.13.1: its API over rule.codes' packages. Not affiliated with apple.

The original is the work of apple, under the Apache 2.0 licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-APACHE` and `NOTICE`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Apple's [swift-metrics](https://github.com/apple/swift-metrics) 2.13.1, over rule.codes' [lock](https://github.com/rule-codes/lock) and [metric](https://github.com/rule-codes/metric).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The modules are still `CoreMetrics`, `Metrics` and `MetricsTestKit`, and Apple's own tests pass against it, unchanged.

| Apple's name | What gives it here |
|---|---|
| The lock behind `MetricsSystem`, the default floating-point counter and meter, `TestMetrics` and `StreamMetricsFactory` | rule.codes' lock, in place of Apple's locks over pthread and Windows. `MetricsSystem.factory` also takes this lock to read, where Apple's lets several readers in at once |
| `TestMetrics.FullKey`, which finds a metric by its label and its dimensions in any order | `Metric.Identity` of rule.codes' metric, with its labels sorted |
| `MetricsFactory`, the five handler protocols, `Counter`, `FloatingPointCounter`, `Gauge`, `Meter`, `Recorder`, `Timer`, `TimeUnit` | Apple's code: a backend implements these protocols, with signed whole amounts and values, and they differ from the counters, gauges and timers of rule.codes' metric |
| `MultiplexMetricsHandler`, `MappingMetricsFactory`, `NOOPMetricsHandler`, `withMetricsFactory`, `StreamMetricsFactory` and the rest of `MetricsTestKit` | Apple's code, over those protocols |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-metrics", from: "2.13.1")
.product(name: "Metrics", package: "swift-metrics")

// This fork
.package(url: "https://github.com/rule-forks/swift-metrics", branch: "main")
.product(name: "Metrics", package: "swift-metrics")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the same for this fork and for Apple's package, so the `package:` names stay and only the URL changes. Where another dependency still takes `https://github.com/apple/swift-metrics`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so there is a line for each form:

```sh
swift package config set-mirror --original https://github.com/apple/swift-metrics --mirror https://github.com/rule-forks/swift-metrics
swift package config set-mirror --original https://github.com/apple/swift-metrics.git --mirror https://github.com/rule-forks/swift-metrics
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 that also takes swift-prometheus 2.5.0 proved these lines on 25 December 2026: with both mirrors it builds and runs. Without them it builds with this fork as well, but SwiftPM warns that two addresses give one package name and that a later version will refuse this.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

The fork's own tests, in `Fork Tests`, cover the lock under many tasks and the keys of `TestMetrics`. They pass against Apple's 2.13.1 too.

No rule.codes package depends on this one.

## Notice

The names, tests and the code marked above as Apple's are Apple's and the Swift Metrics API project authors', under the Apache 2.0 licence in `LICENSE-APACHE`, with their notice in `NOTICE`. Each file that comes from the upstream keeps its header, and a changed one says so.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the Apache 2.0 licence (`LICENSE-APACHE` and `NOTICE`).
