//
//  AppBadgeTodoProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/12.
//

import Foundation

/// 今日待办任务（可选包含已逾期）角标来源
final class AppBadgeTodoProvider: AppBadgeCountProvider,
                                  TodoTaskProcessorDelegate {
    
    let identifier = "todo"
    
    var summaryTitle: String {
        return resGetString("Today's Tasks")
    }
    
    /// 数据变更回调，由 AppBadgeManager 注入
    private var onChange: (() -> Void)?
    
    // MARK: - AppBadgeCountProvider
    func isEnabled(in config: AppBadgeConfig) -> Bool {
        return config.showsTodayTodo
    }
    
    func fetchCount(with config: AppBadgeConfig, completion: @escaping (Int) -> Void) {
        /// 关闭“今日待办任务”时，“包含已逾期任务”不参与统计
        guard config.showsTodayTodo else {
            completion(0)
            return
        }
        
        /// 一次计数查询同时覆盖今日与逾期，避免分别统计今日、逾期时重复计数
        /// 走存储层计数，不抓取任务对象
        TodoRepository.fetchUncompletedTaskCount(on: .now,
                                                 includeOverdue: config.includesOverdueTasks,
                                                 completion: completion)
    }
    
    func startObservingChanges(_ onChange: @escaping () -> Void) {
        self.onChange = onChange
        
        /// 仅任务本身的变化会影响今日未完成任务数
        TodoRepository.addUpdater(self, for: .task)
    }
    
    private func notifyChange() {
        onChange?()
    }
}

// MARK: - TodoTaskProcessorDelegate
extension AppBadgeTodoProvider {
    
    func didChangeRemoteTodoTask(with results: EntityChangeResults<TodoTask>?) {
        notifyChange()
    }
    
    func didCreateTodoTask(_ task: TodoTask) {
        notifyChange()
    }
    
    func didCreateRepeatTodoTasks(_ repeatTasks: [TodoTask], updatedTasks: [TodoTask]) {
        notifyChange()
    }
    
    func didImportTodoTasks(_ tasks: [TodoTask], to list: TodoList?) {
        notifyChange()
    }
    
    func didUpdateTodoTask(_ task: TodoTask, with change: TodoTaskChange) {
        notifyChange()
    }
    
    func didUpdateTodoTasks(with changeInfos: [TodoTaskChangeInfo]) {
        notifyChange()
    }
    
    func didMoveTodoTasks(_ tasks: [TodoTask], to section: TodoSectionFeature) {
        notifyChange()
    }
    
    func didMoveTodoTasksToTrash(_ tasks: [TodoTask]) {
        notifyChange()
    }
    
    func didRestoreTrashTodoTasks(_ tasks: [TodoTask]) {
        notifyChange()
    }
    
    func didEmptyTrash() {
        notifyChange()
    }
    
    func didDeleteTodoTasks(_ tasks: [TodoTask]) {
        notifyChange()
    }
}
