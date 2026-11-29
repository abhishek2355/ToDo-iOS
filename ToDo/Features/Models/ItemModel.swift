import Foundation
import FirebaseFirestore

enum ListPicker: String, CaseIterable, Identifiable {
    case work = "Work"
    case personal = "Personal"
    case none = "None"

    var id: String { rawValue }
}

enum TaskPriority: String, CaseIterable, Identifiable {
    case high = "High"
    case medium = "Medium"
    case low = "Low"

    var id: String { rawValue }
}

enum ItemModelError: LocalizedError {
    case invalidData(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidData(let field):
            return "Task data is missing or invalid: \(field)"
        }
    }
}

struct ItemModel: Identifiable {
    let id: String
    let taskTitle: String
    let taskDescription: String
    let taskDueDate: Date
    let taskList: ListPicker
    let taskPriority: TaskPriority
    let taskIsCompleted: Bool

    func toJSON() -> [String: Any] {
        [
            "taskTitle": taskTitle,
            "taskDescription": taskDescription,
            "taskDueDate": Timestamp(date: taskDueDate),
            "taskList": taskList.rawValue,
            "taskPriority": taskPriority.rawValue,
            "taskIsCompleted": taskIsCompleted
        ]
    }

    static func fromJSON(id: String, json: [String: Any]) throws -> ItemModel {
        guard
            let title = json["taskTitle"] as? String,
            let description = json["taskDescription"] as? String,
            let dueDate = json["taskDueDate"] as? Timestamp,
            let listString = json["taskList"] as? String,
            let list = ListPicker(rawValue: listString),
            let priorityString = json["taskPriority"] as? String,
            let priority = TaskPriority(rawValue: priorityString),
            let isCompleted = json["taskIsCompleted"] as? Bool
        else {
            throw ItemModelError.invalidData("required fields")
        }
        
        return ItemModel(
            id: id,
            taskTitle: title,
            taskDescription: description,
            taskDueDate: dueDate.dateValue(),
            taskList: list,
            taskPriority: priority,
            taskIsCompleted: isCompleted
        )
    }
    

}
