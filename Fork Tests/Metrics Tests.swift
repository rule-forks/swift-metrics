import CoreMetrics
import MetricsTestKit
import Testing

@Suite
struct `Metrics Tests` {
    struct Failure: Swift::Error, Equatable {}

    static func key(_ label: String, _ dimensions: [(String, String)]) throws -> TestMetrics.FullKey {
        let metrics = TestMetrics()
        _ = Counter(label: label, dimensions: dimensions, factory: metrics)
        return try metrics.expectCounter(label, dimensions).key
    }
}

extension `Metrics Tests` {
    @Test
    func `dimensions in another order give the same key`() throws {
        let one = try Self.key("requests", [("path", "/"), ("method", "GET"), ("method", "HEAD")])
        let other = try Self.key("requests", [("method", "HEAD"), ("path", "/"), ("method", "GET")])
        #expect(one == other)
        #expect(one.hashValue == other.hashValue)
    }

    @Test(arguments: [
        ("requests", [("path", "/")]),
        ("requests", [("path", "/"), ("method", "GET"), ("method", "GET")]),
        ("requests", [("path", "GET"), ("method", "/")]),
        ("responses", [("path", "/"), ("method", "GET")]),
    ])
    func `another label, value, name or count of dimensions gives another key`(
        label: String,
        dimensions: [(String, String)]
    ) throws {
        #expect(try Self.key(label, dimensions) != Self.key("requests", [("path", "/"), ("method", "GET")]))
    }

    @Test
    func `a metric keeps its dimensions in the order they were given`() throws {
        let metrics = TestMetrics()
        let counter = Counter(label: "requests", dimensions: [("path", "/"), ("method", "GET")], factory: metrics)
        counter.increment()
        let again = Counter(label: "requests", dimensions: [("method", "GET"), ("path", "/")], factory: metrics)
        again.increment()
        let kept = try metrics.expectCounter("requests", [("method", "GET"), ("path", "/")])
        #expect(kept.dimensions.map(\.0) == ["path", "method"])
        #expect(kept.values == [1, 1])
        #expect(metrics.counters.count == 1)
    }

    @Test
    func `fractions added from many tasks reach the counter whole`() async throws {
        let metrics = TestMetrics()
        let counter = FloatingPointCounter(label: "seconds", factory: metrics)
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<64 {
                group.addTask {
                    for _ in 0..<100 { counter.increment(by: 0.25) }
                }
            }
        }
        #expect(metrics.counterTotal(label: "seconds") == 1600)
    }

    @Test
    func `a meter moved from many tasks ends where the moves add up to`() async throws {
        let metrics = TestMetrics()
        let meter = Meter(label: "level", factory: metrics)
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<64 {
                group.addTask {
                    for _ in 0..<100 {
                        meter.increment(by: 2.0)
                        meter.decrement()
                    }
                }
            }
        }
        #expect(try metrics.expectMeter(meter).lastValue == 6400)
    }

    @Test
    func `the writer lock gives back the value or the error of its body, and is free after`() {
        #expect(MetricsSystem.withWriterLock { 1 } == 1)
        #expect(throws: Failure()) { try MetricsSystem.withWriterLock { throw Failure() } }
        #expect(MetricsSystem.withWriterLock { 2 } == 2)
    }

    @Test
    func `the preferred unit of a timer can be set from many tasks`() async throws {
        let metrics = TestMetrics()
        let timer = Timer(label: "wait", factory: metrics)
        let kept = try metrics.expectTimer(timer)
        timer.recordNanoseconds(2_000_000)
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<64 {
                group.addTask { kept.preferDisplayUnit(.milliseconds) }
            }
        }
        #expect(kept.displayUnit == .milliseconds)
        #expect(kept.valueInPreferredUnit(atIndex: 0) == 2)
    }
}
