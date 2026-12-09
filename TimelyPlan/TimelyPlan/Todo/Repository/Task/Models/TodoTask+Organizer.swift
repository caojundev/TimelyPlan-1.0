//
//  TodoTask+Organizer.swift
//  TimelyPlan
//
//  Created by caojun on 2024/6/27.
//

import Foundation

extension TodoTask {
    
    /// 任务状态
    var status: TodoTaskStaus {
        return isCompleted ? .completed : .todo
    }
    
    /// 开始日期类型
    var startDateType: TodoTaskStartDateType {
        return TodoTaskStartDateType.type(of: self.schedule?.dateInfo?.startDate)
    }

    /// 截止日期类型
    var dueDateType: TodoTaskDueDateType {
        return TodoTaskDueDateType.type(of: self.schedule?.dateInfo?.endDate)
    }
    
    var completionDateType: TodoTaskCompletionDateType? {
        guard let completionDate = self.completionDate, completionDate < Date().endOfDay() else {
            return nil
        }
        
        return TodoTaskCompletionDateType.type(for: completionDate)
    }
}

extension Array where Element == TodoTask {

    /// 未归类分组
    func noneClassifiedTaskGroups() -> [TodoGroup] {
        let type = TodoGroupType.none
        let group = TodoGroup(identifier: type.identifier)
        group.isHeaderHidden = true /// 未归类分组，不显示头视图
        group.title = type.title
        group.tasks = self
        return [group]
    }
    
    /// 按列表归类分组
    func listClassifiedTaskGroups(groupCompleted: Bool = true) -> [TodoGroup] {
        let inboxList = TodoSmartList.inbox.feature
        let (result, completedTasks) = classifiedTasks(groupCompleted: groupCompleted) { task -> TodoListFeature? in
            return task.list ?? inboxList
        }
        let orderedLists = result.keys.filter { $0 != inboxList }.sorted { lList, rList in
            let lName = lList.name ?? ""
            let rName = rList.name ?? ""
            return lName.localizedStandardCompare(rName) == .orderedAscending
        }
        
        let groups = taskGroups(from: result,
                                orderedBy: [inboxList] + orderedLists,
                                identifier: { $0.identifier },
                                title: { list in
                                    if list == inboxList {
                                        return list.name
                                    }
                                    return list.name ?? resGetString("Untitled")
                                },
                                dataItem: { list -> Any? in
                                    if list == inboxList {
                                        return nil
                                    }
                                    return list
                                })
        return groupsByAppendingCompletedGroup(groups, completedTasks: completedTasks)
    }
    
    /// 按完成状态归类分组
    func statusClassifiedTaskGroups() -> [TodoGroup] {
        let dic = statusClassifiedTasks()
        var groups = [TodoGroup]()
        TodoTaskStaus.allCases.forEach { status in
            if let tasks = dic[status], tasks.count > 0 {
                let group = TodoGroup(identifier: status.identifier)
                group.title = status.title
                group.tasks = tasks
                groups.append(group)
            }
        }
        
        return groups
    }
       
    /// 按开始日期归类分组
    func startDateClassifiedTaskGroups(groupCompleted: Bool = true) -> [TodoGroup] {
        let (dic, completedTasks) = classifiedTasks(keys: TodoTaskStartDateType.allCases,
                                                    groupCompleted: groupCompleted) { $0.startDateType }
        let groups = taskGroups(from: dic,
                                orderedBy: TodoTaskStartDateType.allCases,
                                identifier: { $0.identifier },
                                title: { $0.title })
        return groupsByAppendingCompletedGroup(groups, completedTasks: completedTasks)
    }
    
    /// 按截止日期归类分组
    func dueDateClassifiedTaskGroups(groupCompleted: Bool = true) -> [TodoGroup] {
        let (dic, completedTasks) = classifiedTasks(keys: TodoTaskDueDateType.allCases,
                                                    groupCompleted: groupCompleted) { $0.dueDateType }
        let groups = taskGroups(from: dic,
                                orderedBy: TodoTaskDueDateType.allCases,
                                identifier: { $0.identifier },
                                title: { $0.title })
        return groupsByAppendingCompletedGroup(groups, completedTasks: completedTasks)
    }
    
    /// 按完成日期归类分组
    func completionDateClassifiedTaskGroups(groupCompleted: Bool = true) -> [TodoGroup] {
        let (dic, completedTasks) = classifiedTasks(keys: TodoTaskCompletionDateType.allCases,
                                                    groupCompleted: groupCompleted) { $0.completionDateType }
        let groups = taskGroups(from: dic,
                                orderedBy: TodoTaskCompletionDateType.allCases,
                                identifier: { $0.identifier },
                                title: { $0.title })
        return groupsByAppendingCompletedGroup(groups, completedTasks: completedTasks)
    }
    
    /// 按优先级归类分组
    func priorityClassifiedTaskGroups(groupCompleted: Bool = true) -> [TodoGroup] {
        let priorities = TodoTaskPriority.priorities
        let (dic, completedTasks) = classifiedTasks(keys: priorities,
                                                    groupCompleted: groupCompleted) { $0.priority }
        let groups = taskGroups(from: dic,
                                orderedBy: priorities,
                                identifier: { $0.identifier },
                                title: { $0.title })
        return groupsByAppendingCompletedGroup(groups, completedTasks: completedTasks)
    }
    
    /// 按自定义板块归类分组
    func customSectionClassifiedTaskGroups(groupCompleted: Bool = true) -> [TodoGroup] {
        let (dic, completedTasks) = classifiedTasks(groupCompleted: groupCompleted) { task -> TodoSectionFeature? in
            return task.section
        }
        let groups = taskGroups(from: dic,
                                orderedBy: dic.keys.sorted { $0.order < $1.order },
                                identifier: { $0.identifier },
                                title: { $0.name ?? resGetString("None Section") },
                                dataItem: { $0 as Any? })
        return groupsByAppendingCompletedGroup(groups, completedTasks: completedTasks)
    }

    // MARK: - 归类任务字典
    
    /// 按指定键归类任务；遍历时同步收集已完成任务，避免二次筛选
    private func classifiedTasks<Key: Hashable>(keys: [Key] = [],
                                                groupCompleted: Bool,
                                                category: (Element) -> Key?) -> (tasks: [Key: Array<Element>], completed: [Element]) {
        var result: [Key: Array<Element>] = [:]
        keys.forEach { result[$0] = [] }
        var completedTasks = [Element]()
        
        for task in self {
            if groupCompleted && task.isCompleted {
                completedTasks.append(task)
                continue
            }
            
            if let key = category(task) {
                result[key, default: []].append(task)
            }
        }
        
        return (result, completedTasks)
    }
    
    /// 将任务按列表归类并存储在字典中
    func listClassifiedTasks(groupCompleted: Bool = true) -> [TodoListFeature: Array<Element>] {
        let inboxList = TodoSmartList.inbox.feature
        return classifiedTasks(groupCompleted: groupCompleted) { task -> TodoListFeature? in
            return task.list ?? inboxList
        }.tasks
    }

    /// 将待办任务按完成状态归类并存储在字典中
    func statusClassifiedTasks() -> [TodoTaskStaus: Array<Element>] {
        var tasks: [TodoTaskStaus: Array<Element>] = [:]
        TodoTaskStaus.allCases.forEach { status in
            tasks[status] = []
        }
        
        for task in self {
            if task.isCompleted {
                tasks[.completed]?.append(task)
            } else {
                tasks[.todo]?.append(task)
            }
        }
        
        return tasks
    }
    
    /// 将待办任务按开始日期类型归类并存储在字典中
    func startDateClassifiedTasks(groupCompleted: Bool = true) -> [TodoTaskStartDateType: Array<Element>] {
        return classifiedTasks(keys: TodoTaskStartDateType.allCases,
                               groupCompleted: groupCompleted) { $0.startDateType }.tasks
    }
    
    /// 将待办任务按截止日期类型归类并存储在字典中
    func dueDateClassifiedTasks(groupCompleted: Bool = true) -> [TodoTaskDueDateType: Array<Element>] {
        return classifiedTasks(keys: TodoTaskDueDateType.allCases,
                               groupCompleted: groupCompleted) { $0.dueDateType }.tasks
    }
    
    /// 按完成日期类型归类并存储在字典中
    func completionDateClassifiedTasks(groupCompleted: Bool = true) -> [TodoTaskCompletionDateType: Array<Element>] {
        return classifiedTasks(keys: TodoTaskCompletionDateType.allCases,
                               groupCompleted: groupCompleted) { $0.completionDateType }.tasks
    }
    
    /// 将待办任务按优先级归类并存储在字典中
    func priorityClassifiedTasks(groupCompleted: Bool = true) -> [TodoTaskPriority: Array<Element>] {
        return classifiedTasks(keys: TodoTaskPriority.allCases,
                               groupCompleted: groupCompleted) { $0.priority }.tasks
    }
    
    /// 将待办任务按板块归类并存储在字典中
    func customSectionClassifiedTasks(groupCompleted: Bool = true) -> [TodoSectionFeature: Array<Element>] {
        return classifiedTasks(groupCompleted: groupCompleted) { task -> TodoSectionFeature? in
            return task.section
        }.tasks
    }
    
    // MARK: - 分组辅助
    
    /// 按指定顺序从归类字典构建非空分组
    private func taskGroups<Key: Hashable>(from dictionary: [Key: Array<Element>],
                                           orderedBy keys: [Key],
                                           identifier: (Key) -> String,
                                           title: (Key) -> String?,
                                           dataItem: ((Key) -> Any?)? = nil) -> [TodoGroup] {
        var groups = [TodoGroup]()
        for key in keys {
            guard let tasks = dictionary[key], tasks.count > 0 else {
                continue
            }
            
            let group = TodoGroup(identifier: identifier(key))
            group.title = title(key)
            group.tasks = tasks
            if let provider = dataItem {
                group.dataItem = provider(key)
            }
            groups.append(group)
        }
        
        return groups
    }
    
    /// 将已完成任务独立成末尾分组
    private func groupsByAppendingCompletedGroup(_ groups: [TodoGroup],
                                                 completedTasks: [Element]) -> [TodoGroup] {
        guard completedTasks.count > 0 else {
            return groups
        }
        
        let status = GoalTaskCompletionStatus.completed
        let group = TodoGroup(identifier: status.identifier)
        group.title = status.title
        group.tasks = completedTasks
        
        var result = groups
        result.append(group)
        return result
    }
}
