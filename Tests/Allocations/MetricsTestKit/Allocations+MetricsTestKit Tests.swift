#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import CoreMetrics
    import MetricsTestKit
    import Testing

    extension Allocations {

        @Test
        func `TestCounter by hand`() throws {
            let metrics = TestMetrics()
            _ = metrics.makeCounter(label: "a", dimensions: [])
            let counter = try metrics.expectCounter("a")
            Self.record("TestCounter.key", expected: 0) {
                Benchmark.consume(counter.key)
            }
            Self.record("TestCounter.==(_:_:)", expected: 0) {
                Benchmark.consume(counter == counter)
            }
            Self.record("TestCounter.description", expected: 1) {
                Benchmark.consume(counter.description)
            }
            Self.record("TestCounter.increment(by:)", expected: 0) {
                Benchmark.consume(counter.increment(by: 1))
            }
            Self.record("TestCounter.lastValue", expected: 0) {
                Benchmark.consume(counter.lastValue)
            }
            Self.record("TestCounter.totalValue", expected: 1) {
                Benchmark.consume(counter.totalValue)
            }
            Self.record("TestCounter.last", expected: 0) {
                Benchmark.consume(counter.last)
            }
            Self.record("TestCounter.values", expected: 1) {
                Benchmark.consume(counter.values)
            }
            Self.record("TestCounter.reset()", expected: 0) {
                Benchmark.consume(counter.reset())
            }
        }

        @Test
        func `TestMeter by hand`() throws {
            let metrics = TestMetrics()
            _ = metrics.makeMeter(label: "a", dimensions: [])
            let meter = try metrics.expectMeter("a")
            Self.record("TestMeter.key", expected: 0) {
                Benchmark.consume(meter.key)
            }
            Self.record("TestMeter.==(_:_:)", expected: 0) {
                Benchmark.consume(meter == meter)
            }
            Self.record("TestMeter.description", expected: 1) {
                Benchmark.consume(meter.description)
            }
            Self.record("TestMeter.set(_: Int64)", expected: 0) {
                Benchmark.consume(meter.set(Int64(1)))
            }
            Self.record("TestMeter.set(_: Double)", expected: 0) {
                Benchmark.consume(meter.set(1.5))
            }
            Self.record("TestMeter.increment(by:)", expected: 0) {
                Benchmark.consume(meter.increment(by: 1))
            }
            Self.record("TestMeter.decrement(by:)", expected: 0) {
                Benchmark.consume(meter.decrement(by: 1))
            }
            Self.record("TestMeter.lastValue", expected: 0) {
                Benchmark.consume(meter.lastValue)
            }
            Self.record("TestMeter.last", expected: 0) {
                Benchmark.consume(meter.last)
            }
            Self.record("TestMeter.values", expected: 1) {
                Benchmark.consume(meter.values)
            }
        }

        @Test
        func `TestRecorder by hand`() throws {
            let metrics = TestMetrics()
            _ = metrics.makeRecorder(label: "a", dimensions: [], aggregate: true)
            let recorder = try metrics.expectRecorder("a")
            Self.record("TestRecorder.key", expected: 0) {
                Benchmark.consume(recorder.key)
            }
            Self.record("TestRecorder.==(_:_:)", expected: 0) {
                Benchmark.consume(recorder == recorder)
            }
            Self.record("TestRecorder.description", expected: 1) {
                Benchmark.consume(recorder.description)
            }
            Self.record("TestRecorder.record(_: Int64)", expected: 0) {
                Benchmark.consume(recorder.record(Int64(1)))
            }
            Self.record("TestRecorder.record(_: Double)", expected: 0) {
                Benchmark.consume(recorder.record(1.5))
            }
            Self.record("TestRecorder.lastValue", expected: 0) {
                Benchmark.consume(recorder.lastValue)
            }
            Self.record("TestRecorder.last", expected: 0) {
                Benchmark.consume(recorder.last)
            }
            Self.record("TestRecorder.values", expected: 1) {
                Benchmark.consume(recorder.values)
            }
        }

        @Test
        func `TestTimer by hand`() throws {
            let metrics = TestMetrics()
            _ = metrics.makeTimer(label: "a", dimensions: [])
            let timer = try metrics.expectTimer("a")
            timer.recordNanoseconds(1)
            Self.record("TestTimer.key", expected: 0) {
                Benchmark.consume(timer.key)
            }
            Self.record("TestTimer.==(_:_:)", expected: 0) {
                Benchmark.consume(timer == timer)
            }
            Self.record("TestTimer.description", expected: 1) {
                Benchmark.consume(timer.description)
            }
            Self.record("TestTimer.preferDisplayUnit(_:)", expected: 0) {
                Benchmark.consume(timer.preferDisplayUnit(.milliseconds))
            }
            Self.record("TestTimer.valueInPreferredUnit(atIndex:)", expected: 1) {
                Benchmark.consume(timer.valueInPreferredUnit(atIndex: 0))
            }
            Self.record("TestTimer.recordNanoseconds(_:)", expected: 0) {
                Benchmark.consume(timer.recordNanoseconds(1))
            }
            Self.record("TestTimer.lastValue", expected: 0) {
                Benchmark.consume(timer.lastValue)
            }
            Self.record("TestTimer.values", expected: 1) {
                Benchmark.consume(timer.values)
            }
            Self.record("TestTimer.last", expected: 0) {
                Benchmark.consume(timer.last)
            }
        }

        @Test
        func `TestMetrics full key by hand`() throws {
            let metrics = TestMetrics()
            _ = metrics.makeCounter(label: "a", dimensions: [])
            let key = try metrics.expectCounter("a").key
            Self.record("TestMetrics.FullKey.==(_:_:)", expected: 0) {
                Benchmark.consume(key == key)
            }
        }

        @Test
        func `TestMetrics full key hash by hand`() throws {
            let metrics = TestMetrics()
            _ = metrics.makeCounter(label: "a", dimensions: [])
            let key = try metrics.expectCounter("a").key
            Self.record("TestMetrics.FullKey.hash(into:)", expected: 0) {
                var hasher = Hasher()
                key.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `TestMetrics timer of a metric by hand`() {
            let metrics = TestMetrics()
            let timer = Timer(label: "a", dimensions: [], factory: metrics)
            Self.record("TestMetrics.expectTimer(_:)", expected: 0) {
                Benchmark.consume(try? metrics.expectTimer(timer))
            }
        }
    }
#endif
