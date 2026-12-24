// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Metrics API open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift Metrics API project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift Metrics API project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import CoreMetrics

#if canImport(FoundationEssentials)
    internal import FoundationEssentials
#else
    internal import Foundation
#endif

public struct StreamMetricsFactory: MetricsFactory, Sendable {
    private let sink: Sink

    public init(stream: any TextOutputStream & Sendable) {
        self.sink = Sink(stream: stream)
    }
}

private final class Sink: @unchecked Sendable {
    private let lock = Lock()
    private var stream: any (TextOutputStream & Sendable)

    init(stream: any (TextOutputStream & Sendable)) {
        self.stream = stream
    }
}

private struct LineWriter: Sendable {
    let sink: Sink
    let label: String
    let dimensions: [(String, String)]
    let aggregate: Bool?
}

private final class StreamCounterHandler: CounterHandler, Sendable {
    let writer: LineWriter
    init(writer: LineWriter) { self.writer = writer }
}

private final class StreamFloatingPointCounterHandler: FloatingPointCounterHandler, Sendable {
    let writer: LineWriter
    init(writer: LineWriter) { self.writer = writer }
}

private final class StreamMeterHandler: MeterHandler, Sendable {
    let writer: LineWriter
    init(writer: LineWriter) { self.writer = writer }
}

private final class StreamRecorderHandler: RecorderHandler, Sendable {
    let writer: LineWriter
    init(writer: LineWriter) { self.writer = writer }
}

private final class StreamTimerHandler: TimerHandler, Sendable {
    let writer: LineWriter
    init(writer: LineWriter) { self.writer = writer }
}

private struct StandardOutputStream: TextOutputStream, Sendable {
}

extension StreamMetricsFactory {

    public static func standardOutput() -> StreamMetricsFactory {
        StreamMetricsFactory(stream: StandardOutputStream())
    }

    public func makeCounter(label: String, dimensions: [(String, String)]) -> any CounterHandler {
        StreamCounterHandler(writer: self.makeWriter(label: label, dimensions: dimensions))
    }

    public func makeFloatingPointCounter(
        label: String,
        dimensions: [(String, String)]
    ) -> any FloatingPointCounterHandler {
        StreamFloatingPointCounterHandler(
            writer: self.makeWriter(label: label, dimensions: dimensions)
        )
    }

    public func makeMeter(label: String, dimensions: [(String, String)]) -> any MeterHandler {
        StreamMeterHandler(writer: self.makeWriter(label: label, dimensions: dimensions))
    }

    public func makeRecorder(label: String, dimensions: [(String, String)], aggregate: Bool) -> any RecorderHandler {
        StreamRecorderHandler(
            writer: self.makeWriter(label: label, dimensions: dimensions, aggregate: aggregate)
        )
    }

    public func makeTimer(label: String, dimensions: [(String, String)]) -> any TimerHandler {
        StreamTimerHandler(writer: self.makeWriter(label: label, dimensions: dimensions))
    }

    public func destroyCounter(_ handler: any CounterHandler) {}
    public func destroyFloatingPointCounter(_ handler: any FloatingPointCounterHandler) {}
    public func destroyMeter(_ handler: any MeterHandler) {}
    public func destroyRecorder(_ handler: any RecorderHandler) {}
    public func destroyTimer(_ handler: any TimerHandler) {}

    private func makeWriter(
        label: String,
        dimensions: [(String, String)],
        aggregate: Bool? = nil
    ) -> LineWriter {
        LineWriter(sink: self.sink, label: label, dimensions: dimensions, aggregate: aggregate)
    }
}

extension Sink {

    func write(_ line: String) {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.stream.write(line)
    }
}

extension LineWriter {

    func write(_ message: String) {
        self.sink.write(self.format(message: message, key: nil, value: nil))
    }

    func write(_ message: String, key: String, value: String) {
        self.sink.write(self.format(message: message, key: key, value: value))
    }

    private func format(message: String, key: String?, value: String?) -> String {
        var line = message
        line += " metric.name=\(self.label)"
        if !self.dimensions.isEmpty {
            line += " metric.dimensions=["
            line += self.dimensions.map { "\($0.0)=\($0.1)" }.joined(separator: ",")
            line += "]"
        }
        if let aggregate = self.aggregate {
            line += " metric.aggregate=\(aggregate)"
        }
        if let key, let value {
            line += " \(key)=\(value)"
        }
        line += "\n"
        return line
    }
}

extension StreamCounterHandler {

    func increment(by amount: Int64) {
        self.writer.write("increment counter", key: "metric.amount", value: "\(amount)")
    }

    func reset() {
        self.writer.write("reset counter")
    }
}

extension StreamFloatingPointCounterHandler {

    func increment(by amount: Double) {
        self.writer.write(
            "increment floating-point counter",
            key: "metric.amount",
            value: "\(amount)"
        )
    }

    func reset() {
        self.writer.write("reset floating-point counter")
    }
}

extension StreamMeterHandler {

    func set(_ value: Int64) {
        self.writer.write("set meter", key: "metric.value", value: "\(value)")
    }

    func set(_ value: Double) {
        self.writer.write("set meter", key: "metric.value", value: "\(value)")
    }

    func increment(by amount: Double) {
        self.writer.write("increment meter", key: "metric.delta", value: "\(amount)")
    }

    func decrement(by amount: Double) {
        self.writer.write("decrement meter", key: "metric.delta", value: "\(amount)")
    }
}

extension StreamRecorderHandler {

    func record(_ value: Int64) {
        self.writer.write("record value", key: "metric.value", value: "\(value)")
    }

    func record(_ value: Double) {
        self.writer.write("record value", key: "metric.value", value: "\(value)")
    }
}

extension StreamTimerHandler {

    func recordNanoseconds(_ duration: Int64) {
        self.writer.write("record duration", key: "metric.nanoseconds", value: "\(duration)")
    }
}

extension StandardOutputStream {
    func write(_ string: String) {
        print(string, terminator: "")
    }
}
