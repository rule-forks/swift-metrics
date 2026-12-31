#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Dispatch
    import Foundation
    import Metrics
    import Testing

    extension Allocations {
        @Test
        func `Timer records by hand`() {
            let timer = Timer(label: "t", dimensions: [], factory: NOOPMetricsHandler.instance)
            let start = DispatchTime.now()
            let interval = DispatchTimeInterval.milliseconds(1)
            let seconds: TimeInterval = 0.5
            Self.record("Timer.recordInterval(since:end:)", expected: 0) {
                Benchmark.consume(timer.recordInterval(since: start, end: start))
            }
            Self.record("Timer.record(_: DispatchTimeInterval)", expected: 0) {
                Benchmark.consume(timer.record(interval))
            }
            Self.record("Timer.record(_: TimeInterval)", expected: 0) {
                Benchmark.consume(timer.record(seconds))
            }
            Self.record("Timer.record(duration:)", expected: 0) {
                Benchmark.consume(timer.record(duration: .milliseconds(1)))
            }
        }

        @Test
        func `Timer measures on a clock by hand`() {
            let timer = Timer(label: "t", dimensions: [], factory: NOOPMetricsHandler.instance)
            Self.record("Timer.measure(clock:body:)", expected: 0) {
                Benchmark.consume(timer.measure(clock: ContinuousClock()) { 1 })
            }
        }

        @Test
        func `Timer measures an async body on a clock by hand`() async {
            let timer = Timer(label: "t", dimensions: [], factory: NOOPMetricsHandler.instance)
            await Self.record("Timer.measure(clock:isolation:body:)", expected: 0) {
                Benchmark.consume(await timer.measure(clock: ContinuousClock()) { 1 })
            }
        }
    }
#endif
