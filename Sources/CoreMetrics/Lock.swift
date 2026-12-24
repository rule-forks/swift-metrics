// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Metrics API open source project
//
// Copyright (c) 2018-2026 Apple Inc. and the Swift Metrics API project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift Metrics API project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2017-2026 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

internal import Lock

package final class Lock: Sendable {
    // SAFETY: the original's API is synchronous and callable from any thread, so no actor; the caller holds the lock between two calls.
    private let mutex = Mutex<Void>(())

    package init() {}
}

extension Lock {

    package func lock() {
        self.mutex._unsafeLock()
    }

    package func unlock() {
        self.mutex._unsafeUnlock()
    }

    package func withLock<T, Failure: Swift::Error>(_ body: () throws(Failure) -> T) throws(Failure) -> T {
        self.lock()
        defer {
            self.unlock()
        }
        return try body()
    }
}
