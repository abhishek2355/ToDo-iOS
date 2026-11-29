import FirebaseFirestore

enum TaskServiceError: LocalizedError {
    case notSignedIn
    case missingSnapshot

    var errorDescription: String? {
        switch self {
        case .notSignedIn:
            return "Your task session is still starting. Please try again shortly."
        case .missingSnapshot:
            return "Firestore returned no task data."
        }
    }
}

final class TaskService {

    private let database = Firestore.firestore()

    private func taskCollection(for userID: String) -> CollectionReference {
        database
            .collection("users")
            .document(userID)
            .collection("tasks")
    }

    func addTask(newTask: ItemModel, userID: String) async throws {
        try await taskCollection(for: userID)
            .document(newTask.id)
            .setData(newTask.toJSON())
    }

    func fetchTasks(
        userID: String,
        onChange: @escaping ([ItemModel]) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration {
        taskCollection(for: userID).addSnapshotListener { snapshot, error in
            if let error {
                onError(error)
                return
            }

            guard let snapshot else {
                onError(TaskServiceError.missingSnapshot)
                return
            }

            do {
                let tasks = try snapshot.documents.map { document in
                    try ItemModel.fromJSON(id: document.documentID, json: document.data())
                }
                onChange(tasks)
            } catch {
                onError(error)
            }
        }
    }

    func deleteTask(taskID: String, userID: String) async throws {
        try await taskCollection(for: userID)
            .document(taskID)
            .delete()
    }

    func setTaskCompleted(taskID: String, userID: String, isCompleted: Bool) async throws {
        try await taskCollection(for: userID)
            .document(taskID)
            .updateData(["taskIsCompleted" : isCompleted])
    }
}
