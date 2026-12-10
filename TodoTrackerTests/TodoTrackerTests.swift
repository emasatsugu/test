import SwiftData
import XCTest
@testable import TodoTracker

final class TodoTrackerTests: XCTestCase {
    func testFilterSeparatesOpenAndDone() {
        let open = Todo(title: "Buy milk")
        let done = Todo(title: "Walk", isDone: true)

        XCTAssertTrue(TaskFilter.open.includes(open))
        XCTAssertFalse(TaskFilter.open.includes(done))
        XCTAssertTrue(TaskFilter.done.includes(done))
        XCTAssertFalse(TaskFilter.done.includes(open))
        XCTAssertTrue(TaskFilter.all.includes(open))
        XCTAssertTrue(TaskFilter.all.includes(done))
    }

    @MainActor
    func testInsertAndDeleteRoundTrip() throws {
        let container = try ModelContainer(
            for: Todo.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        context.insert(Todo(title: "Write notes"))

        let stored = try context.fetch(FetchDescriptor<Todo>())
        XCTAssertEqual(stored.map(\.title), ["Write notes"])

        for todo in stored {
            context.delete(todo)
        }
        XCTAssertTrue(try context.fetch(FetchDescriptor<Todo>()).isEmpty)
    }
}
