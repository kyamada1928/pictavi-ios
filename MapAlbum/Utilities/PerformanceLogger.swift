import Foundation

#if DEBUG
enum PerformanceLogger {
    static func measure<T>(_ label: String, operation: () -> T) -> T {
        let start = CFAbsoluteTimeGetCurrent()
        let result = operation()
        let duration = (CFAbsoluteTimeGetCurrent() - start) * 1_000
        print("[Perf] \(label): \(String(format: "%.2f", duration))ms")
        return result
    }

    static func measure<T>(_ label: String, operation: () async -> T) async -> T {
        let start = CFAbsoluteTimeGetCurrent()
        let result = await operation()
        let duration = (CFAbsoluteTimeGetCurrent() - start) * 1_000
        print("[Perf] \(label): \(String(format: "%.2f", duration))ms")
        return result
    }

    static func log(_ message: String) {
        print("[Perf] \(message)")
    }
}
#else
enum PerformanceLogger {
    static func measure<T>(_ label: String, operation: () -> T) -> T {
        operation()
    }

    static func measure<T>(_ label: String, operation: () async -> T) async -> T {
        await operation()
    }

    static func log(_ message: String) {}
}
#endif
