//
//  HelperFunctionsTests.swift
//  RecipeAPITests
//

import os
import XCTest
@testable import RecipeAPI

final class HelperFunctionsTests: XCTestCase {

    private final class DummyContext {
        var callCount = 0
        var receivedValues: [String] = []
    }

    // MARK: - strongify (0 arguments)

    func test_strongify_invokesClosureWhileContextIsAlive() {
        let context = DummyContext()
        trackForMemoryLeaks(context)

        let closure = strongify(weak: context) { strongContext in
            strongContext.callCount += 1
        }

        closure()
        closure()

        XCTAssertEqual(context.callCount, 2)
    }

    func test_strongify_doesNotInvokeClosureAfterContextIsDeallocated() {
        var context: DummyContext? = DummyContext()
        var invoked = false

        let closure = strongify(weak: context) { _ in
            invoked = true
        }

        context = nil
        closure()

        XCTAssertFalse(invoked)
    }

    func test_strongify_doesNotInvokeClosureWhenContextIsNil() {
        let context: DummyContext? = nil
        var invoked = false

        let closure = strongify(weak: context) { _ in
            invoked = true
        }

        closure()

        XCTAssertFalse(invoked)
    }

    // MARK: - strongify (1 argument)

    func test_strongifyWithArgument_invokesClosureAndForwardsArgumentWhileContextIsAlive() {
        let context = DummyContext()
        trackForMemoryLeaks(context)

        let closure: (String) -> Void = strongify(weak: context) { strongContext, value in
            strongContext.receivedValues.append(value)
        }

        closure("first")
        closure("second")

        XCTAssertEqual(context.receivedValues, ["first", "second"])
    }

    func test_strongifyWithArgument_doesNotInvokeClosureAfterContextIsDeallocated() {
        var context: DummyContext? = DummyContext()
        var receivedValue: String?

        let closure: (String) -> Void = strongify(weak: context) { _, value in
            receivedValue = value
        }

        context = nil
        closure("ignored")

        XCTAssertNil(receivedValue)
    }

    // MARK: - guaranteeMainThread

    func test_guaranteeMainThread_executesSynchronouslyWhenAlreadyOnMainThread() {
        XCTAssertTrue(Thread.isMainThread)

        let executed = OSAllocatedUnfairLock(initialState: false)
        guaranteeMainThread {
            XCTAssertTrue(Thread.isMainThread)
            executed.withLock { $0 = true }
        }

        XCTAssertTrue(executed.withLock { $0 })
    }

    func test_guaranteeMainThread_dispatchesToMainThreadFromBackgroundQueue() {
        let expectation = expectation(description: "Wait for main thread execution")

        DispatchQueue.global(qos: .userInitiated).async {
            XCTAssertFalse(Thread.isMainThread)

            guaranteeMainThread {
                XCTAssertTrue(Thread.isMainThread)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 1.0)
    }

}
