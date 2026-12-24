// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Metrics API open source project
//
// Copyright (c) 2018-2019 Apple Inc. and the Swift Metrics API project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift Metrics API project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

@_exported public import CoreMetrics

@_exported public import class CoreMetrics.Timer

#if canImport(FoundationEssentials)
    public import FoundationEssentials
#else
    public import Foundation
#endif

#if canImport(Dispatch)
    public import Dispatch

    extension Timer {
        @inlinable
        public static func measure<T>(
            label: String,
            dimensions: [(String, String)] = [],
            body: @escaping () throws -> T
        ) rethrows -> T {
            let timer = Timer(label: label, dimensions: dimensions)
            return try measure(with: timer, body: body)
        }

        @inlinable
        public static func measure<T>(
            label: String,
            dimensions: [(String, String)] = [],
            factory: any MetricsFactory,
            body: @escaping () throws -> T
        ) rethrows -> T {
            let timer = Timer(label: label, dimensions: dimensions, factory: factory)
            return try measure(with: timer, body: body)
        }

        @inlinable
        internal static func measure<T>(
            with timer: Timer,
            body: @escaping () throws -> T
        ) rethrows -> T {
            let start = DispatchTime.now().uptimeNanoseconds
            defer {
                let delta = DispatchTime.now().uptimeNanoseconds - start
                timer.recordNanoseconds(delta)
            }
            return try body()
        }

        public func recordInterval(since: DispatchTime, end: DispatchTime = .now()) {
            self.recordNanoseconds(end.uptimeNanoseconds - since.uptimeNanoseconds)
        }

        @inlinable
        public func record(_ duration: DispatchTimeInterval) {
            let duration = Optional(duration)
            switch duration {
            case .nanoseconds(let value):
                self.recordNanoseconds(value)

            case .microseconds(let value):
                self.recordMicroseconds(value)

            case .milliseconds(let value):
                self.recordMilliseconds(value)

            case .seconds(let value):
                self.recordSeconds(value)

            case .never:
                self.record(0)

            default:
                self.record(0)
            }
        }
    }
#endif

extension Timer {
    @inlinable
    public func record(_ duration: TimeInterval) {
        self.recordSeconds(duration)
    }
}

extension Timer {
    @available(macOS 13, iOS 16, tvOS 16, watchOS 9, *)
    @inlinable
    public func record(duration: Duration) {
        let seconds = duration.components.seconds.multipliedReportingOverflow(by: 1_000_000_000)
        guard !seconds.overflow else { return self.recordNanoseconds(Int64.max) }

        let nanoseconds = seconds.partialValue.addingReportingOverflow(duration.components.attoseconds / 1_000_000_000)
        guard !nanoseconds.overflow else { return self.recordNanoseconds(Int64.max) }

        self.recordNanoseconds(nanoseconds.partialValue)
    }

    @inlinable
    @available(macOS 13, iOS 16, tvOS 16, watchOS 9, *)
    public func measure<Result, Failure: Swift.Error, Clock: _Concurrency.Clock>(
        clock: Clock = .continuous,
        body: () throws(Failure) -> Result
    ) throws(Failure) -> Result where Clock.Duration == Duration {
        let start = clock.now
        defer {
            self.record(duration: start.duration(to: clock.now))
        }
        return try body()
    }

    @inlinable
    @available(macOS 13, iOS 16, tvOS 16, watchOS 9, *)
    public func measure<Result, Failure: Swift.Error, Clock: _Concurrency.Clock>(
        clock: Clock = .continuous,
        isolation: isolated (any Actor)? = #isolation,
        body: @concurrent () async throws(Failure) -> sending Result
    ) async throws(Failure) -> sending Result where Clock.Duration == Duration {
        let start = clock.now
        defer {
            self.record(duration: start.duration(to: clock.now))
        }
        return try await body()
    }
}
