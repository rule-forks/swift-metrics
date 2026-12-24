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

public final class Counter {
    @_documentation(visibility: internal)
    @usableFromInline
    package let _handler: any CounterHandler
    @_documentation(visibility: internal)
    @usableFromInline
    package let _factory: any MetricsFactory
    public let label: String
    public let dimensions: [(String, String)]

    public init(label: String, dimensions: [(String, String)], handler: any CounterHandler, factory: any MetricsFactory) {
        self.label = label
        self.dimensions = dimensions
        self._handler = handler
        self._factory = factory
    }

    public convenience init(label: String, dimensions: [(String, String)], handler: any CounterHandler) {
        self.init(
            label: label,
            dimensions: dimensions,
            handler: handler,
            factory: MetricsSystem.factory
        )
    }
}

extension Counter {
    public convenience init(label: String, dimensions: [(String, String)] = []) {
        self.init(label: label, dimensions: dimensions, factory: MetricsSystem.factory)
    }

    public convenience init(label: String, dimensions: [(String, String)] = [], factory: any MetricsFactory) {
        let handler = factory.makeCounter(label: label, dimensions: dimensions)
        self.init(label: label, dimensions: dimensions, handler: handler, factory: factory)
    }

    @inlinable
    public func destroy() {
        self._factory.destroyCounter(self._handler)
    }
}

extension Counter: CustomStringConvertible {
    public var description: String {
        "Counter(\(self.label), dimensions: \(self.dimensions))"
    }
}

public final class FloatingPointCounter {
    @_documentation(visibility: internal)
    @usableFromInline
    package let _handler: any FloatingPointCounterHandler
    @_documentation(visibility: internal)
    @usableFromInline
    package let _factory: any MetricsFactory
    public let label: String
    public let dimensions: [(String, String)]

    public init(
        label: String,
        dimensions: [(String, String)],
        handler: any FloatingPointCounterHandler,
        factory: any MetricsFactory
    ) {
        self.label = label
        self.dimensions = dimensions
        self._handler = handler
        self._factory = factory
    }

    public convenience init(label: String, dimensions: [(String, String)], handler: any FloatingPointCounterHandler) {
        self.init(
            label: label,
            dimensions: dimensions,
            handler: handler,
            factory: MetricsSystem.factory
        )
    }
}

extension FloatingPointCounter {
    public convenience init(label: String, dimensions: [(String, String)] = []) {
        self.init(label: label, dimensions: dimensions, factory: MetricsSystem.factory)
    }

    public convenience init(label: String, dimensions: [(String, String)] = [], factory: any MetricsFactory) {
        let handler = factory.makeFloatingPointCounter(label: label, dimensions: dimensions)
        self.init(label: label, dimensions: dimensions, handler: handler, factory: factory)
    }

    @inlinable
    public func destroy() {
        self._factory.destroyFloatingPointCounter(self._handler)
    }
}

extension FloatingPointCounter: CustomStringConvertible {
    public var description: String {
        "FloatingPointCounter(\(self.label), dimensions: \(self.dimensions))"
    }
}

public final class Gauge: Recorder, @unchecked Sendable {
    public convenience init(label: String, dimensions: [(String, String)] = []) {
        self.init(label: label, dimensions: dimensions, aggregate: false)
    }

    public convenience init(label: String, dimensions: [(String, String)] = [], factory: any MetricsFactory) {
        self.init(label: label, dimensions: dimensions, aggregate: false, factory: factory)
    }
}

public final class Meter {
    @_documentation(visibility: internal)
    @usableFromInline
    package let _handler: any MeterHandler
    @usableFromInline
    @_documentation(visibility: internal)
    package let _factory: any MetricsFactory
    public let label: String
    public let dimensions: [(String, String)]

    public init(label: String, dimensions: [(String, String)], handler: any MeterHandler, factory: any MetricsFactory) {
        self.label = label
        self.dimensions = dimensions
        self._handler = handler
        self._factory = factory
    }

    public convenience init(label: String, dimensions: [(String, String)], handler: any MeterHandler) {
        self.init(label: label, dimensions: dimensions, handler: handler, factory: MetricsSystem.factory)
    }
}

extension Meter {
    public convenience init(label: String, dimensions: [(String, String)] = [], factory: any MetricsFactory) {
        let handler = factory.makeMeter(label: label, dimensions: dimensions)
        self.init(label: label, dimensions: dimensions, handler: handler, factory: factory)
    }

    public convenience init(label: String, dimensions: [(String, String)] = []) {
        self.init(label: label, dimensions: dimensions, factory: MetricsSystem.factory)
    }

    @inlinable
    public func destroy() {
        self._factory.destroyMeter(self._handler)
    }
}

extension Meter: CustomStringConvertible {
    public var description: String {
        "\(type(of: self))(\(self.label), dimensions: \(self.dimensions))"
    }
}

public class Recorder {
    @_documentation(visibility: internal)
    @usableFromInline
    package let _handler: any RecorderHandler
    @_documentation(visibility: internal)
    @usableFromInline
    package let _factory: any MetricsFactory
    public let label: String
    public let dimensions: [(String, String)]
    public let aggregate: Bool

    public init(
        label: String,
        dimensions: [(String, String)],
        aggregate: Bool,
        handler: any RecorderHandler,
        factory: any MetricsFactory
    ) {
        self.label = label
        self.dimensions = dimensions
        self.aggregate = aggregate
        self._handler = handler
        self._factory = factory
    }

    public convenience init(label: String, dimensions: [(String, String)], aggregate: Bool, handler: any RecorderHandler) {
        self.init(
            label: label,
            dimensions: dimensions,
            aggregate: aggregate,
            handler: handler,
            factory: MetricsSystem.factory
        )
    }

    @inlinable
    public func record<DataType: BinaryInteger>(_ value: DataType) {
        self._handler.record(Int64(value))
    }

    @inlinable
    public func record<DataType: BinaryFloatingPoint>(_ value: DataType) {
        self._handler.record(Double(value))
    }
}

extension Recorder {
    public convenience init(label: String, dimensions: [(String, String)] = [], aggregate: Bool = true) {
        self.init(label: label, dimensions: dimensions, aggregate: aggregate, factory: MetricsSystem.factory)
    }

    public convenience init(
        label: String,
        dimensions: [(String, String)] = [],
        aggregate: Bool = true,
        factory: any MetricsFactory
    ) {
        let handler = factory.makeRecorder(label: label, dimensions: dimensions, aggregate: aggregate)
        self.init(label: label, dimensions: dimensions, aggregate: aggregate, handler: handler, factory: factory)
    }

    @inlinable
    public func destroy() {
        self._factory.destroyRecorder(self._handler)
    }
}

extension Recorder: CustomStringConvertible {
    public var description: String {
        "\(type(of: self))(\(self.label), dimensions: \(self.dimensions), aggregate: \(self.aggregate))"
    }
}

public struct TimeUnit: Equatable, Sendable {

    private let code: Code
    public let scaleFromNanoseconds: UInt64

    private init(code: Code, scaleFromNanoseconds: UInt64) {
        assert(scaleFromNanoseconds > 0, "invalid scale from nanoseconds")

        self.code = code
        self.scaleFromNanoseconds = scaleFromNanoseconds
    }
}

public final class Timer {
    @_documentation(visibility: internal)
    @usableFromInline
    package let _handler: any TimerHandler
    @_documentation(visibility: internal)
    @usableFromInline
    package let _factory: any MetricsFactory
    public let label: String
    public let dimensions: [(String, String)]

    public init(label: String, dimensions: [(String, String)], handler: any TimerHandler, factory: any MetricsFactory) {
        self.label = label
        self.dimensions = dimensions
        self._handler = handler
        self._factory = factory
    }

    public convenience init(label: String, dimensions: [(String, String)], handler: any TimerHandler) {
        self.init(label: label, dimensions: dimensions, handler: handler, factory: MetricsSystem.factory)
    }
}

extension Timer {
    public convenience init(label: String, dimensions: [(String, String)] = [], factory: any MetricsFactory) {
        let handler = factory.makeTimer(label: label, dimensions: dimensions)
        self.init(label: label, dimensions: dimensions, handler: handler, factory: factory)
    }

    public convenience init(label: String, dimensions: [(String, String)] = []) {
        self.init(label: label, dimensions: dimensions, factory: MetricsSystem.factory)
    }

    public convenience init(
        label: String,
        dimensions: [(String, String)] = [],
        preferredDisplayUnit displayUnit: TimeUnit,
        factory: any MetricsFactory
    ) {
        let handler = factory.makeTimer(label: label, dimensions: dimensions)
        handler.preferDisplayUnit(displayUnit)
        self.init(label: label, dimensions: dimensions, handler: handler, factory: factory)
    }

    public convenience init(
        label: String,
        dimensions: [(String, String)] = [],
        preferredDisplayUnit displayUnit: TimeUnit
    ) {
        self.init(
            label: label,
            dimensions: dimensions,
            preferredDisplayUnit: displayUnit,
            factory: MetricsSystem.factory
        )
    }

    @inlinable
    public func destroy() {
        self._factory.destroyTimer(self._handler)
    }
}

extension Timer: CustomStringConvertible {
    public var description: String {
        "Timer(\(self.label), dimensions: \(self.dimensions))"
    }
}

public enum MetricsSystem {
}

public protocol MetricsFactory: _SwiftMetricsSendableProtocol {
    func makeCounter(label: String, dimensions: [(String, String)]) -> any CounterHandler

    func makeFloatingPointCounter(label: String, dimensions: [(String, String)]) -> any FloatingPointCounterHandler

    func makeMeter(label: String, dimensions: [(String, String)]) -> any MeterHandler

    func makeRecorder(label: String, dimensions: [(String, String)], aggregate: Bool) -> any RecorderHandler

    func makeTimer(label: String, dimensions: [(String, String)]) -> any TimerHandler

    func destroyCounter(_ handler: any CounterHandler)

    func destroyMeter(_ handler: any MeterHandler)

    func destroyFloatingPointCounter(_ handler: any FloatingPointCounterHandler)

    func destroyRecorder(_ handler: any RecorderHandler)

    func destroyTimer(_ handler: any TimerHandler)
}

internal final class AccumulatingRoundingFloatingPointCounter: FloatingPointCounterHandler {
    private let lock = Lock()
    private let counterHandler: any CounterHandler
    private let factory: any MetricsFactory
    internal var fraction: Double = 0

    init(label: String, dimensions: [(String, String)], factory: any MetricsFactory) {
        self.counterHandler = factory.makeCounter(label: label, dimensions: dimensions)
        self.factory = factory
    }
}

internal final class AccumulatingMeter: MeterHandler, @unchecked Sendable {
    private let recorderHandler: any RecorderHandler
    private var value: Double = 0
    private let lock = Lock()
    private let factory: any MetricsFactory

    init(label: String, dimensions: [(String, String)], factory: any MetricsFactory) {
        self.recorderHandler = factory.makeRecorder(label: label, dimensions: dimensions, aggregate: true)
        self.factory = factory
    }
}

extension MetricsFactory {
    public func makeFloatingPointCounter(label: String, dimensions: [(String, String)]) -> any FloatingPointCounterHandler {
        AccumulatingRoundingFloatingPointCounter(label: label, dimensions: dimensions, factory: self)
    }

    public func destroyFloatingPointCounter(_ handler: any FloatingPointCounterHandler) {
        (handler as? AccumulatingRoundingFloatingPointCounter)?.destroy()
    }
}

extension MetricsFactory {
    public func makeMeter(label: String, dimensions: [(String, String)]) -> any MeterHandler {
        AccumulatingMeter(label: label, dimensions: dimensions, factory: self)
    }

    public func destroyMeter(_ handler: any MeterHandler) {
        (handler as? AccumulatingMeter)?.destroy()
    }
}

public protocol CounterHandler: AnyObject, _SwiftMetricsSendableProtocol {
    func increment(by: Int64)

    func reset()
}

public protocol FloatingPointCounterHandler: AnyObject, _SwiftMetricsSendableProtocol {
    func increment(by: Double)

    func reset()
}

public protocol RecorderHandler: AnyObject, _SwiftMetricsSendableProtocol {
    func record(_ value: Int64)
    func record(_ value: Double)
}

public protocol MeterHandler: AnyObject, _SwiftMetricsSendableProtocol {
    func set(_ value: Int64)
    func set(_ value: Double)

    func increment(by: Double)

    func decrement(by: Double)
}

public protocol TimerHandler: AnyObject, _SwiftMetricsSendableProtocol {
    func recordNanoseconds(_ duration: Int64)

    func preferDisplayUnit(_ unit: TimeUnit)
}

extension TimerHandler {
    public func preferDisplayUnit(_ unit: TimeUnit) {
    }
}

public final class MultiplexMetricsHandler: MetricsFactory {
    private let factories: [any MetricsFactory]
    public init(factories: [any MetricsFactory]) {
        self.factories = factories
    }
}

public final class NOOPMetricsHandler: MetricsFactory, CounterHandler, FloatingPointCounterHandler, MeterHandler,
    RecorderHandler, TimerHandler
{

    private init() {}
}

extension MetricsSystem: Sendable {}

extension Counter: Sendable {}
extension FloatingPointCounter: Sendable {}
extension Recorder: @unchecked Sendable {}
extension Timer: Sendable {}
extension Meter: Sendable {}
extension AccumulatingRoundingFloatingPointCounter: @unchecked Sendable {}

@preconcurrency public protocol _SwiftMetricsSendableProtocol: Sendable {}

extension Counter {

    @inlinable
    public func increment<DataType: BinaryInteger>(by amount: DataType) {
        self._handler.increment(by: Int64(amount))
    }

    @inlinable
    public func increment() {
        self.increment(by: 1)
    }

    @inlinable
    public func reset() {
        self._handler.reset()
    }
}

extension FloatingPointCounter {

    @inlinable
    public func increment<DataType: BinaryFloatingPoint>(by amount: DataType) {
        self._handler.increment(by: Double(amount))
    }

    @inlinable
    public func increment() {
        self.increment(by: 1.0)
    }

    @inlinable
    public func reset() {
        self._handler.reset()
    }
}

extension Meter {

    @inlinable
    public func set<DataType: BinaryInteger>(_ value: DataType) {
        self._handler.set(Int64(value))
    }

    @inlinable
    public func set<DataType: BinaryFloatingPoint>(_ value: DataType) {
        self._handler.set(Double(value))
    }

    @inlinable
    public func increment<DataType: BinaryFloatingPoint>(by amount: DataType) {
        self._handler.increment(by: Double(amount))
    }

    @inlinable
    public func increment() {
        self.increment(by: 1.0)
    }

    @inlinable
    public func decrement<DataType: BinaryFloatingPoint>(by amount: DataType) {
        self._handler.decrement(by: Double(amount))
    }

    @inlinable
    public func decrement() {
        self.decrement(by: 1.0)
    }
}

extension TimeUnit {
    private enum Code: Equatable, Sendable {
        case nanoseconds
        case microseconds
        case milliseconds
        case seconds
        case minutes
        case hours
        case days
    }

    public static let nanoseconds = TimeUnit(code: .nanoseconds, scaleFromNanoseconds: 1)
    public static let microseconds = TimeUnit(code: .microseconds, scaleFromNanoseconds: 1000)
    public static let milliseconds = TimeUnit(
        code: .milliseconds,
        scaleFromNanoseconds: 1000 * TimeUnit.microseconds.scaleFromNanoseconds
    )
    public static let seconds = TimeUnit(
        code: .seconds,
        scaleFromNanoseconds: 1000 * TimeUnit.milliseconds.scaleFromNanoseconds
    )
    public static let minutes = TimeUnit(
        code: .minutes,
        scaleFromNanoseconds: 60 * TimeUnit.seconds.scaleFromNanoseconds
    )
    public static let hours = TimeUnit(code: .hours, scaleFromNanoseconds: 60 * TimeUnit.minutes.scaleFromNanoseconds)
    public static let days = TimeUnit(code: .days, scaleFromNanoseconds: 24 * TimeUnit.hours.scaleFromNanoseconds)
}

extension Timer {

    @inlinable
    public func recordNanoseconds(_ duration: Int64) {
        self._handler.recordNanoseconds(duration)
    }

    @inlinable
    public func recordNanoseconds<DataType: BinaryInteger>(_ duration: DataType) {
        self.recordNanoseconds(duration >= Int64.max ? Int64.max : Int64(duration))
    }

    @inlinable
    public func recordMicroseconds<DataType: BinaryInteger>(_ duration: DataType) {
        guard duration <= Int64.max else { return self.recordNanoseconds(Int64.max) }

        let result = Int64(duration).multipliedReportingOverflow(by: 1000)
        if result.overflow {
            self.recordNanoseconds(Int64.max)
        } else {
            self.recordNanoseconds(result.partialValue)
        }
    }

    @inlinable
    public func recordMicroseconds<DataType: BinaryFloatingPoint>(_ duration: DataType) {
        let nanoseconds = Double(duration) * 1000
        self.recordNanoseconds(nanoseconds < Double(Int64.max) ? Int64(nanoseconds) : Int64.max)
    }

    @inlinable
    public func recordMilliseconds<DataType: BinaryInteger>(_ duration: DataType) {
        guard duration <= Int64.max else { return self.recordNanoseconds(Int64.max) }

        let result = Int64(duration).multipliedReportingOverflow(by: 1_000_000)
        if result.overflow {
            self.recordNanoseconds(Int64.max)
        } else {
            self.recordNanoseconds(result.partialValue)
        }
    }

    @inlinable
    public func recordMilliseconds<DataType: BinaryFloatingPoint>(_ duration: DataType) {
        let nanoseconds = Double(duration) * 1_000_000
        self.recordNanoseconds(nanoseconds < Double(Int64.max) ? Int64(nanoseconds) : Int64.max)
    }

    @inlinable
    public func recordSeconds<DataType: BinaryInteger>(_ duration: DataType) {
        guard duration <= Int64.max else { return self.recordNanoseconds(Int64.max) }

        let result = Int64(duration).multipliedReportingOverflow(by: 1_000_000_000)
        if result.overflow {
            self.recordNanoseconds(Int64.max)
        } else {
            self.recordNanoseconds(result.partialValue)
        }
    }

    @inlinable
    public func recordSeconds<DataType: BinaryFloatingPoint>(_ duration: DataType) {
        let nanoseconds = Double(duration) * 1_000_000_000
        self.recordNanoseconds(nanoseconds < Double(Int64.max) ? Int64(nanoseconds) : Int64.max)
    }
}

extension MetricsSystem {
    private static let _factory = FactoryBox(NOOPMetricsHandler.instance)

    public static func bootstrap(_ factory: any MetricsFactory) {
        self._factory.replaceFactory(factory, validate: true)
    }

    internal static func bootstrapInternal(_ factory: any MetricsFactory) {
        self._factory.replaceFactory(factory, validate: false)
    }

    public static var factory: any MetricsFactory {
        if #available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *) {
            self._taskLocalFactory ?? self._factory.underlying
        } else {
            self._factory.underlying
        }
    }

    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    @TaskLocal
    @usableFromInline
    internal static var _taskLocalFactory: (any MetricsFactory)?

    @available(*, deprecated, renamed: "factory")
    @inlinable
    public static var currentFactory: any MetricsFactory {
        factory
    }

    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    @usableFromInline
    internal static func withTaskLocalFactory<R, Failure: Swift::Error>(
        _ factory: any MetricsFactory,
        operation: () throws(Failure) -> R
    ) throws(Failure) -> R {
        let result = $_taskLocalFactory.withValue(factory) { () -> Result<R, Failure> in
            do throws(Failure) {
                return .success(try operation())
            } catch {
                return .failure(error)
            }
        }
        return try result.get()
    }

    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    @usableFromInline
    nonisolated(nonsending) internal static func withTaskLocalFactory<R, Failure: Swift::Error>(
        _ factory: any MetricsFactory,
        operation: nonisolated(nonsending) () async throws(Failure) -> R
    ) async throws(Failure) -> R {
        let result = await $_taskLocalFactory.withValue(factory) { () async -> Result<R, Failure> in
            do throws(Failure) {
                return .success(try await operation())
            } catch {
                return .failure(error)
            }
        }
        return try result.get()
    }

    public static func withWriterLock<T>(_ body: () throws -> T) rethrows -> T {
        try self._factory.withWriterLock(body)
    }

    private final class FactoryBox: @unchecked Sendable {
        private let lock = Lock()
        fileprivate var _underlying: any MetricsFactory
        private var initialized = false

        init(_ underlying: any MetricsFactory) {
            self._underlying = underlying
        }

        func replaceFactory(_ factory: any MetricsFactory, validate: Bool) {
            self.lock.withLock {
                precondition(
                    !validate || !self.initialized,
                    "metrics system can only be initialized once per process. currently used factory: \(self._underlying)"
                )
                self._underlying = factory
                self.initialized = true
            }
        }

        var underlying: any MetricsFactory {
            self.lock.withLock {
                self._underlying
            }
        }

        func withWriterLock<T>(_ body: () throws -> T) rethrows -> T {
            try self.lock.withLock(body)
        }
    }
}

extension AccumulatingRoundingFloatingPointCounter {

    func increment(by amount: Double) {
        guard !amount.isNaN else { return }
        guard !amount.isInfinite else { return }
        guard amount.sign == .plus else { return }
        guard !amount.isZero else { return }

        if amount.exponent >= 63 {
            self.lock.withLock {
                self.counterHandler.increment(by: .max)
            }
        } else {
            var (increment, fraction) = self.integerAndFractionComponents(of: amount)
            self.lock.withLock {
                self.fraction += fraction
                let (integer, fraction) = integerAndFractionComponents(of: self.fraction)
                increment += integer
                self.fraction = fraction
                if increment > 0 {
                    self.counterHandler.increment(by: increment)
                }
            }
        }
    }

    @inline(__always)
    private func integerAndFractionComponents(of value: Double) -> (Int64, Double) {
        let integer = Int64(value)
        let fraction = value - value.rounded(.towardZero)
        return (integer, fraction)
    }

    func reset() {
        self.lock.withLock {
            self.fraction = 0
            self.counterHandler.reset()
        }
    }

    func destroy() {
        self.factory.destroyCounter(self.counterHandler)
    }
}

extension AccumulatingMeter {

    func set(_ value: Int64) {
        self._set(Double(value))
    }

    func set(_ value: Double) {
        self._set(value)
    }

    func increment(by amount: Double) {
        guard !amount.isNaN else {
            return
        }
        guard !amount.isInfinite else {
            return
        }
        guard amount.sign == .plus else {
            return
        }
        guard !amount.isZero else {
            return
        }

        let newValue: Double = self.lock.withLock {
            self.value += amount
            return self.value
        }
        self.recorderHandler.record(newValue)
    }

    func decrement(by amount: Double) {
        guard !amount.isNaN else {
            return
        }
        guard !amount.isInfinite else {
            return
        }
        guard amount.sign == .plus else {
            return
        }
        guard !amount.isZero else {
            return
        }

        let newValue: Double = self.lock.withLock {
            self.value -= amount
            return self.value
        }
        self.recorderHandler.record(newValue)
    }

    private func _set(_ value: Double) {
        self.lock.withLock {
            self.value = value
        }
        self.recorderHandler.record(value)
    }

    func destroy() {
        self.factory.destroyRecorder(self.recorderHandler)
    }
}

extension MultiplexMetricsHandler {

    public func makeCounter(label: String, dimensions: [(String, String)]) -> any CounterHandler {
        MuxCounter(factories: self.factories, label: label, dimensions: dimensions)
    }

    public func makeFloatingPointCounter(label: String, dimensions: [(String, String)]) -> any FloatingPointCounterHandler {
        MuxFloatingPointCounter(factories: self.factories, label: label, dimensions: dimensions)
    }

    public func makeMeter(label: String, dimensions: [(String, String)]) -> any MeterHandler {
        MuxMeter(factories: self.factories, label: label, dimensions: dimensions)
    }

    public func makeRecorder(label: String, dimensions: [(String, String)], aggregate: Bool) -> any RecorderHandler {
        MuxRecorder(factories: self.factories, label: label, dimensions: dimensions, aggregate: aggregate)
    }

    public func makeTimer(label: String, dimensions: [(String, String)]) -> any TimerHandler {
        MuxTimer(factories: self.factories, label: label, dimensions: dimensions)
    }

    public func destroyCounter(_ handler: any CounterHandler) {
        guard let mux = handler as? MuxCounter else { return }
        for (factory, counter) in zip(self.factories, mux.counters) {
            factory.destroyCounter(counter)
        }
    }

    public func destroyFloatingPointCounter(_ handler: any FloatingPointCounterHandler) {
        guard let mux = handler as? MuxFloatingPointCounter else { return }
        for (factory, counter) in zip(self.factories, mux.counters) {
            factory.destroyFloatingPointCounter(counter)
        }
    }

    public func destroyMeter(_ handler: any MeterHandler) {
        guard let mux = handler as? MuxMeter else { return }
        for (factory, meter) in zip(self.factories, mux.meters) {
            factory.destroyMeter(meter)
        }
    }

    public func destroyRecorder(_ handler: any RecorderHandler) {
        guard let mux = handler as? MuxRecorder else { return }
        for (factory, recorder) in zip(self.factories, mux.recorders) {
            factory.destroyRecorder(recorder)
        }
    }

    public func destroyTimer(_ handler: any TimerHandler) {
        guard let mux = handler as? MuxTimer else { return }
        for (factory, timer) in zip(self.factories, mux.timers) {
            factory.destroyTimer(timer)
        }
    }

    private final class MuxCounter: CounterHandler {
        let counters: [any CounterHandler]
        public init(factories: [any MetricsFactory], label: String, dimensions: [(String, String)]) {
            self.counters = factories.map { $0.makeCounter(label: label, dimensions: dimensions) }
        }

        func increment(by amount: Int64) {
            for counter in self.counters { counter.increment(by: amount) }
        }

        func reset() {
            for counter in self.counters { counter.reset() }
        }
    }

    private final class MuxFloatingPointCounter: FloatingPointCounterHandler {
        let counters: [any FloatingPointCounterHandler]
        public init(factories: [any MetricsFactory], label: String, dimensions: [(String, String)]) {
            self.counters = factories.map { $0.makeFloatingPointCounter(label: label, dimensions: dimensions) }
        }

        func increment(by amount: Double) {
            for counter in self.counters { counter.increment(by: amount) }
        }

        func reset() {
            for counter in self.counters { counter.reset() }
        }
    }

    private final class MuxMeter: MeterHandler {
        let meters: [any MeterHandler]
        public init(factories: [any MetricsFactory], label: String, dimensions: [(String, String)]) {
            self.meters = factories.map { $0.makeMeter(label: label, dimensions: dimensions) }
        }

        func set(_ value: Int64) {
            for meter in self.meters { meter.set(value) }
        }

        func set(_ value: Double) {
            for meter in self.meters { meter.set(value) }
        }

        func increment(by amount: Double) {
            for meter in self.meters { meter.increment(by: amount) }
        }

        func decrement(by amount: Double) {
            for meter in self.meters { meter.decrement(by: amount) }
        }
    }

    private final class MuxRecorder: RecorderHandler {
        let recorders: [any RecorderHandler]
        public init(factories: [any MetricsFactory], label: String, dimensions: [(String, String)], aggregate: Bool) {
            self.recorders = factories.map {
                $0.makeRecorder(label: label, dimensions: dimensions, aggregate: aggregate)
            }
        }

        func record(_ value: Int64) {
            for recorder in self.recorders { recorder.record(value) }
        }

        func record(_ value: Double) {
            for recorder in self.recorders { recorder.record(value) }
        }
    }

    private final class MuxTimer: TimerHandler {
        let timers: [any TimerHandler]
        public init(factories: [any MetricsFactory], label: String, dimensions: [(String, String)]) {
            self.timers = factories.map { $0.makeTimer(label: label, dimensions: dimensions) }
        }

        func recordNanoseconds(_ duration: Int64) {
            for timer in self.timers { timer.recordNanoseconds(duration) }
        }

        func preferDisplayUnit(_ unit: TimeUnit) {
            for timer in self.timers { timer.preferDisplayUnit(unit) }
        }
    }
}

extension NOOPMetricsHandler {
    public static let instance = NOOPMetricsHandler()

    public func makeCounter(label: String, dimensions: [(String, String)]) -> any CounterHandler {
        self
    }

    public func makeFloatingPointCounter(label: String, dimensions: [(String, String)]) -> any FloatingPointCounterHandler {
        self
    }

    public func makeMeter(label: String, dimensions: [(String, String)]) -> any MeterHandler {
        self
    }

    public func makeRecorder(label: String, dimensions: [(String, String)], aggregate: Bool) -> any RecorderHandler {
        self
    }

    public func makeTimer(label: String, dimensions: [(String, String)]) -> any TimerHandler {
        self
    }

    public func destroyCounter(_: any CounterHandler) {}
    public func destroyFloatingPointCounter(_: any FloatingPointCounterHandler) {}
    public func destroyMeter(_: any MeterHandler) {}
    public func destroyRecorder(_: any RecorderHandler) {}
    public func destroyTimer(_: any TimerHandler) {}

    public func increment(by: Int64) {}
    public func increment(by: Double) {}
    public func decrement(by: Double) {}
    public func reset() {}
    public func record(_: Int64) {}
    public func record(_: Double) {}
    public func recordNanoseconds(_: Int64) {}
    public func set(_: Int64) {}
    public func set(_: Double) {}
}
