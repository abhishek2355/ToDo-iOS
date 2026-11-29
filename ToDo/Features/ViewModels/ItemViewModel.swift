import Combine
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class ItemViewModel: ObservableObject {

    private var authenticatedUserID: String? {
        Auth.auth().currentUser?.uid
    }

    @Published var listItems: [ItemModel] = []
    @Published var errorMessage: String?

    private let taskService = TaskService()
    private var taskListener: ListenerRegistration?

    func addNewItem(
        taskTitle: String,
        taskDescription: String,
        taskDueDate: Date,
        taskList: ListPicker,
        taskPriority: TaskPriority
    ) async throws {

        guard let userID = authenticatedUserID else {
            throw TaskServiceError.notSignedIn
        }

        let task = ItemModel(
            id: UUID().uuidString,
            taskTitle: taskTitle,
            taskDescription: taskDescription,
            taskDueDate: taskDueDate,
            taskList: taskList,
            taskPriority: taskPriority,
            taskIsCompleted: false
        )
        try await taskService.addTask(newTask: task, userID: userID)
    }

    func fetchTasks() {
        guard taskListener == nil else { return }
        
        guard let userID = authenticatedUserID else {
            errorMessage = TaskServiceError.notSignedIn.localizedDescription
            return
        }

        taskListener = taskService.fetchTasks(
            userID: userID,
            onChange: { [weak self] data in
                Task { @MainActor in
                    self?.listItems = data
                }
            },
            onError: { [weak self] error in
                Task { @MainActor in
                    self?.errorMessage = error.localizedDescription
                }
            })
    }

    func deleteTask(_ item: ItemModel) async {
        guard let userID = authenticatedUserID else {
            errorMessage = TaskServiceError.notSignedIn.localizedDescription
            return
        }

        do {
            try await taskService.deleteTask(taskID: item.id, userID: userID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func setTaskCompleted(itemID: String, isCompleted: Bool) async {
        guard let userID = authenticatedUserID else {
            errorMessage = TaskServiceError.notSignedIn.localizedDescription
            return
        }

        do {
            try await taskService.setTaskCompleted(taskID: itemID, userID: userID, isCompleted: isCompleted)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
