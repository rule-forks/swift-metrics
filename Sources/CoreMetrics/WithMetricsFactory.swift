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

@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
@inlinable
public func withMetricsFactory<Result, Failure: Swift.Error>(
    _ factory: any MetricsFactory,
    _ operation: () throws(Failure) -> Result
) throws(Failure) -> Result {
    try MetricsSystem.withTaskLocalFactory(factory, operation: operation)
}

@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
@inlinable
nonisolated(nonsending) public func withMetricsFactory<Result, Failure: Swift.Error>(
    _ factory: any MetricsFactory,
    _ operation: nonisolated(nonsending) () async throws(Failure) -> Result
) async throws(Failure) -> Result {
    try await MetricsSystem.withTaskLocalFactory(factory, operation: operation)
}
