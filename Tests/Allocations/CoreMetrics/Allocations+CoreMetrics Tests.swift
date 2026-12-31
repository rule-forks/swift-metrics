#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import CoreMetrics
    import Testing

    extension Allocations {
        @Test
        func `MultiplexMetricsHandler floating point counter by hand`() {
            let handler = MultiplexMetricsHandler(factories: [NOOPMetricsHandler.instance])
            let counter = handler.makeFloatingPointCounter(label: "c", dimensions: [])
            Self.record("MultiplexMetricsHandler.makeFloatingPointCounter(label:dimensions:)", expected: 2) {
                Benchmark.consume(handler.makeFloatingPointCounter(label: "c", dimensions: []))
            }
            Self.record("MultiplexMetricsHandler.destroyFloatingPointCounter(_:)", expected: 0) {
                Benchmark.consume(handler.destroyFloatingPointCounter(counter))
            }
        }

        @Test
        func `MultiplexMetricsHandler meter by hand`() {
            let handler = MultiplexMetricsHandler(factories: [NOOPMetricsHandler.instance])
            let meter = handler.makeMeter(label: "m", dimensions: [])
            Self.record("MultiplexMetricsHandler.makeMeter(label:dimensions:)", expected: 2) {
                Benchmark.consume(handler.makeMeter(label: "m", dimensions: []))
            }
            Self.record("MultiplexMetricsHandler.destroyMeter(_:)", expected: 0) {
                Benchmark.consume(handler.destroyMeter(meter))
            }
        }
    }
#endif
