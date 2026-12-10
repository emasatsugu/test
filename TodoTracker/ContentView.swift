import SwiftData
import SwiftUI

enum TaskFilter: String, CaseIterable, Identifiable {
    case open
    case done
    case all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .open: "Open"
        case .done: "Done"
        case .all: "All"
        }
    }

    var emptyTitle: String {
        switch self {
        case .open: "No open tasks"
        case .done: "No finished tasks"
        case .all: "No tasks"
        }
    }

    var emptyDetail: String {
        switch self {
        case .open: "Add a task below."
        case .done: "Finished tasks appear here."
        case .all: "Add a task below."
        }
    }

    var emptySymbol: String {
        switch self {
        case .open: "checklist"
        case .done: "checkmark.circle"
        case .all: "tray"
        }
    }

    func includes(_ todo: Todo) -> Bool {
        switch self {
        case .open: !todo.isDone
        case .done: todo.isDone
        case .all: true
        }
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Todo.createdAt) private var todos: [Todo]
    @State private var draft = ""
    @State private var filter: TaskFilter = .open
    @FocusState private var isDraftFocused: Bool

    private var visibleTodos: [Todo] {
        todos.filter { filter.includes($0) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Show", selection: $filter) {
                    ForEach(TaskFilter.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("task-filter")
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 4)

                Group {
                    if visibleTodos.isEmpty {
                        ContentUnavailableView(
                            filter.emptyTitle,
                            systemImage: filter.emptySymbol,
                            description: Text(filter.emptyDetail)
                        )
                    } else {
                        List {
                            ForEach(visibleTodos) { todo in
                                TaskRow(todo: todo)
                            }
                            .onDelete(perform: delete)
                        }
                        .listStyle(.plain)
                        .scrollDismissesKeyboard(.interactively)
                    }
                }
            }
            .navigationTitle("Tasks")
            .toolbar {
                if !visibleTodos.isEmpty {
                    EditButton()
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                addBar
            }
        }
    }

    private var trimmedDraft: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var addBar: some View {
        HStack(spacing: 12) {
            TextField("Add a task", text: $draft)
                .textFieldStyle(.plain)
                .focused($isDraftFocused)
                .submitLabel(.done)
                .onSubmit(addTask)
                .accessibilityIdentifier("task-draft")
            Button(action: addTask) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }
            .disabled(trimmedDraft.isEmpty)
            .accessibilityLabel("Add task")
            .accessibilityIdentifier("add-task")
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private func addTask() {
        let title = trimmedDraft
        guard !title.isEmpty else { return }
        modelContext.insert(Todo(title: title))
        draft = ""
    }

    private func delete(at offsets: IndexSet) {
        for todo in offsets.map({ visibleTodos[$0] }) {
            modelContext.delete(todo)
        }
    }
}

private struct TaskRow: View {
    @Bindable var todo: Todo

    var body: some View {
        HStack(spacing: 12) {
            Button {
                todo.isDone.toggle()
            } label: {
                Image(systemName: todo.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(todo.isDone ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(todo.isDone ? "Mark open" : "Mark done")

            Text(todo.title)
                .strikethrough(todo.isDone)
                .foregroundStyle(todo.isDone ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("task-title")
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Todo.self, inMemory: true)
}
