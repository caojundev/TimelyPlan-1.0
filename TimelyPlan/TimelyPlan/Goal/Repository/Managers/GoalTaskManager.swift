//
//  GoalTaskManager.swift
//  TimelyPlan
//
//  Created by caojun on 2026/9/4.
//

import Foundation
import CoreData

class GoalTaskManager {
    
    /// 目标任务处理更新器
    let updater = GoalTaskProcessorUpdater()
    
    /// 目标计划更新器（目标任务变化后刷新目标进度时使用）
    var planUpdater: GoalPlanProcessorUpdater?
    
    /// 默认上下文对象
    var context: NSManagedObjectContext {
        return .defaultContext
    }
    
    // MARK: - 获取目标任务
    /// 同步获取所有目标任务
    func getAllGoalTasks() -> [GoalTask]? {
        return CDGoalTask.getAllGoalTasks()?.toGoalTasks
    }
    
    /// 同步获取所有未完成目标任务
    func getActiveGoalTasks() -> [GoalTask]? {
        return CDGoalTask.getActiveGoalTasks()?.toGoalTasks
    }
    
    /// 获取特定标识的目标任务
    func getGoalTask(withIdentifier identifier: String) -> GoalTask? {
        guard let content = CDGoalTask.getGoalTask(withIdentifier: identifier) else {
            return nil
        }
        
        return GoalTask(content: content)
    }
    
    // MARK: - 异步获取目标任务
    func fetchGoalTasks(of goalPlan: GoalPlan,
                        completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchGoalTasks(of: goalPlan) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    /// 异步获取指定标识目标计划的任务数目
    func fetchNumberOfGoalTasks(withPlanIdentifier identifier: String,
                                showCompleted: Bool = true,
                                completion: @escaping (Int) -> Void) {
        CDGoalTask.fetchNumberOfGoalTasks(withPlanIdentifier: identifier,
                                          showCompleted: showCompleted,
                                          completion: completion)
    }
    
    /// 同步获取指定标识目标计划的任务数目
    /// - Parameters:
    ///   - identifier: 目标计划标识
    ///   - showCompleted: 是否包含已完成任务
    /// - Returns: 任务数目（查询失败时为 0）
    func getNumberOfGoalTasks(withPlanIdentifier identifier: String,
                              showCompleted: Bool = true) -> Int {
        return CDGoalTask.getNumberOfGoalTasks(withPlanIdentifier: identifier,
                                               showCompleted: showCompleted)
    }
    
    /// 同步获取指定标识目标计划的已完成任务数目
    /// - Parameter identifier: 目标计划标识
    /// - Returns: 已完成任务数目（查询失败时为 0）
    func getNumberOfCompletedGoalTasks(withPlanIdentifier identifier: String) -> Int {
        return CDGoalTask.getNumberOfCompletedGoalTasks(withPlanIdentifier: identifier)
    }
    
    /// 异步获取所有收件箱目标任务（未归属任何目标计划）
    func fetchInboxGoalTasks(completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchInboxGoalTasks { results in
            completion(results?.toGoalTasks)
        }
    }
    
    /// 异步获取收件箱目标任务数目
    func fetchNumberOfInboxGoalTasks(completion: @escaping (Int) -> Void) {
        CDGoalTask.fetchNumberOfInboxGoalTasks(completion: completion)
    }
    
    /// 同步获取收件箱目标任务数目
    /// - Returns: 任务数目（查询失败时为 0）
    func getNumberOfInboxGoalTasks() -> Int {
        return CDGoalTask.getNumberOfInboxGoalTasks()
    }
    
    /// 同步获取收件箱已完成任务数目
    /// - Returns: 已完成任务数目（查询失败时为 0）
    func getNumberOfCompletedInboxGoalTasks() -> Int {
        return CDGoalTask.getNumberOfCompletedInboxGoalTasks()
    }
    
    
    func fetchAllGoalTasks(showCompleted: Bool = true,
                           completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchAllGoalTasks(showCompleted: showCompleted) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    func fetchActiveGoalTasks(completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchActiveGoalTasks { results in
            completion(results?.toGoalTasks)
        }
    }
    
    func fetchCalendarEventGoalTasks(in range: DateInterval,
                                     completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchCalendarEventGoalTasks(in: range) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    func fetchMyDayEventGoalTasks(in range: DateInterval,
                                  completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchMyDayEventGoalTasks(in: range) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    /// 获取甘特图目标任务
    func fetchGanttEventGoalTasks(in range: DateInterval,
                                  showCompleted: Bool = true,
                                  completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchGanttEventGoalTasks(in: range,
                                            showCompleted: showCompleted) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    func fetchNotifiableGoalTasks(completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.fetchNotifiableGoalTasks { results in
            completion(results?.toGoalTasks)
        }
    }
    
    /// 获取特定区间内已完成的目标任务
    func fetchCompletedGoalTasks(in range: DateRange,
                                 completion: @escaping ([GoalTask]?) -> Void) {
        guard let start = range.startDate, let end = range.endDate else {
            completion(nil)
            return
        }
        
        let dateInterval = DateInterval(start: start, end: end)
        CDGoalTask.fetchCompletedGoalTasks(in: dateInterval) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    /// 搜索目标任务
    func searchGoalTasks(containText text: String,
                         showCompleted: Bool = true,
                         completion: @escaping ([GoalTask]?) -> Void) {
        CDGoalTask.searchGoalTasks(containText: text,
                                   showCompleted: showCompleted) { results in
            completion(results?.toGoalTasks)
        }
    }
    
    // MARK: - 创建目标任务
    /// 创建目标任务（按 editingTask.goalPlan 归属目标计划，收件箱表示不属于任何目标计划）
    @discardableResult
    func createGoalTask(with editingTask: GoalEditingTask) -> GoalTask? {
        guard let content = CDGoalTask.newGoalTask(with: editingTask) else {
            return nil
        }
        
        let goalTask = GoalTask(content: content)
        updater.didCreateGoalTask(goalTask)
        HandyRecord.updateChangeCount()
        
        /// 新增任务后刷新所属目标整体进度
        refreshGoalPlanProgress(with: content.goalPlan)
        return goalTask
    }
    
    // MARK: - 更新目标任务
    /// 使用编辑模型整体更新目标任务
    @discardableResult
    func updateGoalTask(_ goalTask: GoalTask,
                        with editingTask: GoalEditingTask) -> GoalTask? {
        guard !goalTask.isSameTask(as: editingTask),
              let content = CDGoalTask.getGoalTask(withIdentifier: goalTask.identifier) else {
            return nil
        }
        
        let oldEditingTask = goalTask.editingTask
        /// 记录修改前的所属目标计划，用于刷新原目标整体进度
        let oldPlanContent = content.goalPlan
        content.update(with: editingTask)
        let updatedGoalTask = GoalTask(content: content)
        let change: GoalTaskChange = .content(oldValue: oldEditingTask, newValue: editingTask)
        updater.didUpdateGoalTask(updatedGoalTask, with: change)
        HandyRecord.updateChangeCount()
        
        /// 修改任务后刷新原目标与新目标的整体进度
        refreshGoalPlanProgress(with: oldPlanContent)
        refreshGoalPlanProgress(with: content.goalPlan)
        
        if goalTask.name != editingTask.name {
            /// 更新对应专注会话的任务快照
            var feature = goalTask.feature
            feature.snapshotName = editingTask.name
            FocusRepository.updateSession(with: feature)
        }
        
        return updatedGoalTask
    }
    
    func updateGoalTask(_ goalTask: GoalTask, name: String?) {
        guard goalTask.name != name, CDGoalTask.updateGoalTask(goalTask, name: name) else {
            return
        }
        
        let change: GoalTaskChange = .name(oldValue: goalTask.name, newValue: name)
        updater.didUpdateGoalTask(goalTask, with: change)
        HandyRecord.updateChangeCount()
        
        /// 更新对应专注会话的任务快照
        var feature = goalTask.feature
        feature.snapshotName = name
        FocusRepository.updateSession(with: feature)
    }
    
    func updateGoalTask(_ goalTask: GoalTask, note: String?) {
        guard goalTask.note != note, CDGoalTask.updateGoalTask(goalTask, note: note) else {
            return
        }
        
        let change: GoalTaskChange = .note(oldValue: goalTask.note, newValue: note)
        updater.didUpdateGoalTask(goalTask, with: change)
        HandyRecord.updateChangeCount()
    }
    
    func updateGoalTask(_ goalTask: GoalTask, steps: [TodoStep]?) {
        guard CDGoalTask.updateGoalTask(goalTask, steps: steps) else {
            return
        }
        
        let change: GoalTaskChange = .step(oldValue: goalTask.steps, newValue: steps)
        updater.didUpdateGoalTask(goalTask, with: change)
        HandyRecord.updateChangeCount()
    }
    
    // MARK: - 记录进度
    /// 更新当前数值，达到目标数值时自动标记为完成
    func updateGoalTask(_ goalTask: GoalTask, currentValue: Int64) {
        guard let validatedValue = CDGoalTask.updateGoalTask(goalTask,
                                                             currentValue: currentValue) else {
            return
        }
        
        let change: GoalTaskChange = .progress(oldValue: goalTask.currentValue,
                                               newValue: validatedValue)
        updater.didUpdateGoalTask(goalTask, with: change)
        
        /// 达成目标后自动完成
        if !goalTask.isCompleted,
           GoalTask.progressFraction(initialValue: goalTask.initialValue,
                                     targetValue: goalTask.targetValue,
                                     currentValue: validatedValue) >= 1.0 {
            updateGoalTasks([goalTask], isCompleted: true)
        }
        
        HandyRecord.updateChangeCount()
        
        /// 数值进度变化后刷新目标整体进度
        if let content = CDGoalTask.getGoalTask(withIdentifier: goalTask.identifier) {
            refreshGoalPlanProgress(with: content.goalPlan)
        }
    }
    
    /// 自动记录一次进度
    func autoRecordProgress(for goalTask: GoalTask) {
        guard let currentValue = goalTask.autoRecordedCurrentValue() else {
            return
        }
        
        updateGoalTask(goalTask, currentValue: currentValue)
    }
    
    // MARK: - 完成状态
    func updateGoalTask(_ goalTask: GoalTask, isCompleted: Bool) {
        updateGoalTasks([goalTask], isCompleted: isCompleted)
    }
    
    func updateGoalTasks(_ goalTasks: [GoalTask], isCompleted: Bool) {
        var goalTasksToUpdate = [GoalTask]()
        for goalTask in goalTasks {
            if goalTask.isCompleted != isCompleted {
                goalTasksToUpdate.append(goalTask)
            }
        }
        
        guard goalTasksToUpdate.count > 0,
              CDGoalTask.updateGoalTasks(goalTasksToUpdate, isCompleted: isCompleted) else {
            return
        }
        
        if goalTasksToUpdate.count == 1 {
            let goalTask = goalTasksToUpdate[0]
            let change: GoalTaskChange = .completed(oldValue: goalTask.isCompleted,
                                                    newValue: isCompleted)
            updater.didUpdateGoalTask(goalTask, with: change)
        } else {
            var changeInfos = [GoalTaskChangeInfo]()
            for goalTask in goalTasksToUpdate {
                let change: GoalTaskChange = .completed(oldValue: goalTask.isCompleted,
                                                        newValue: isCompleted)
                changeInfos.append(GoalTaskChangeInfo(goalTask: goalTask, change: change))
            }
            
            updater.didUpdateGoalTasks(with: changeInfos)
        }
        
        HandyRecord.updateChangeCount()
        
        /// 完成状态变化后刷新目标整体进度
        for goalTask in goalTasksToUpdate {
            if let content = CDGoalTask.getGoalTask(withIdentifier: goalTask.identifier) {
                refreshGoalPlanProgress(with: content.goalPlan)
            }
        }
    }
    
    // MARK: - 我的一天
    func updateGoalTask(_ goalTask: GoalTask, isAddedToMyDay: Bool) {
        updateGoalTasks([goalTask], isAddedToMyDay: isAddedToMyDay)
    }
    
    func updateGoalTasks(_ goalTasks: [GoalTask], isAddedToMyDay: Bool) {
        var goalTasksToUpdate = [GoalTask]()
        for goalTask in goalTasks {
            if goalTask.isAddedToMyDay != isAddedToMyDay {
                goalTasksToUpdate.append(goalTask)
            }
        }
        
        guard goalTasksToUpdate.count > 0,
              CDGoalTask.updateGoalTasks(goalTasksToUpdate, isAddedToMyDay: isAddedToMyDay) else {
            return
        }
        
        if goalTasksToUpdate.count == 1 {
            let goalTask = goalTasksToUpdate[0]
            let change: GoalTaskChange = .myDay(oldValue: goalTask.isAddedToMyDay,
                                                newValue: isAddedToMyDay)
            updater.didUpdateGoalTask(goalTask, with: change)
        } else {
            var changeInfos = [GoalTaskChangeInfo]()
            for goalTask in goalTasksToUpdate {
                let change: GoalTaskChange = .myDay(oldValue: goalTask.isAddedToMyDay,
                                                    newValue: isAddedToMyDay)
                changeInfos.append(GoalTaskChangeInfo(goalTask: goalTask, change: change))
            }
            
            updater.didUpdateGoalTasks(with: changeInfos)
        }
        
        HandyRecord.updateChangeCount()
    }
    
    // MARK: - 删除目标任务
    func deleteGoalTask(_ goalTask: GoalTask) {
        guard  let cdTask = CDGoalTask.getGoalTask(withIdentifier: goalTask.identifier) else {
            return
        }
   
        let planContent = cdTask.goalPlan
        
        /// 从计划删除
        planContent?.removeFromTasks(cdTask)
        NSManagedObjectContext.defaultContext.delete(cdTask)
        
        refreshGoalPlanProgress(with: planContent)
        updater.didDeleteGoalTasks([goalTask])
        HandyRecord.updateChangeCount()
    }
    
    // MARK: - 移动目标任务
    /// 将目标任务移动到新的目标计划
    func moveGoalTask(_ goalTask: GoalTask, to goalPlan: GoalPlan) {
        guard goalTask.goalPlan?.identifier != goalPlan.identifier,
              let cdTask = CDGoalTask.getGoalTask(withIdentifier: goalTask.identifier) else {
            return
        }
        
        /// 记录移动前的目标计划，用于移动后刷新进度
        let oldPlanContent = cdTask.goalPlan
        
        guard CDGoalTask.moveGoalTask(goalTask, to: goalPlan) else {
            return
        }
        
        let updatedGoalTask = GoalTask(content: cdTask)
        let change: GoalTaskChange = .move(oldValue: goalTask.goalPlan,
                                           newValue: updatedGoalTask.goalPlan)
        updater.didUpdateGoalTask(updatedGoalTask, with: change)
        HandyRecord.updateChangeCount()
        
        /// 移动后刷新原目标与新目标的整体进度
        refreshGoalPlanProgress(with: oldPlanContent)
        refreshGoalPlanProgress(in: goalPlan)
    }
    
    /// 将目标任务移动到收件箱（不归属任何目标计划）
    func moveGoalTaskToInbox(_ goalTask: GoalTask) {
        guard !goalTask.planFeature.isInbox,
              let cdTask = CDGoalTask.getGoalTask(withIdentifier: goalTask.identifier) else {
            return
        }
        
        /// 记录移动前的目标计划，用于移动后刷新进度
        let oldPlanContent = cdTask.goalPlan
        
        cdTask.updateGoalPlan(.inboxFeature)
        cdTask.modificationDate = .now
        
        let updatedGoalTask = GoalTask(content: cdTask)
        let change: GoalTaskChange = .move(oldValue: goalTask.goalPlan,
                                           newValue: updatedGoalTask.goalPlan)
        updater.didUpdateGoalTask(updatedGoalTask, with: change)
        HandyRecord.updateChangeCount()
        
        /// 移动后刷新原目标整体进度
        refreshGoalPlanProgress(with: oldPlanContent)
    }
    
    // MARK: - 排序
    func reorderGoalTask(_ sourceTask: GoalTask,
                        postion: TodoTaskInsertPosition,
                        targetTask: GoalTask,
                        in goalPlan: GoalPlan) {

        guard CDGoalTask.reorderTask(sourceTask, postion: postion, targetTask: targetTask, in: goalPlan) else {
            return
        }
        
        updater.didReorderGoalTask(sourceTask, in: goalPlan)
        HandyRecord.updateChangeCount()
    }

    // MARK: - 目标进度刷新
    /// 按目标计划刷新整体进度
    private func refreshGoalPlanProgress(in goalPlan: GoalPlan) {
        guard let planContent = CDGoalPlan.getGoalPlan(withIdentifier: goalPlan.identifier) else {
            return
        }
        
        refreshGoalPlanProgress(with: planContent)
    }
    
    /// 按 CoreData 目标计划对象刷新整体进度，进度变化时通知更新器
    private func refreshGoalPlanProgress(with planContent: CDGoalPlan?) {
        guard let planContent = planContent else {
            return
        }
        
        let oldProgress = planContent.progress
        planContent.updateProgress()
        let newProgress = planContent.progress
        guard oldProgress != newProgress else {
            return
        }
        
        let change: GoalPlanChange = .progress(oldValue: oldProgress,
                                               newValue: newProgress)
        planUpdater?.didUpdateGoalPlan(GoalPlan(content: planContent), with: change)
        HandyRecord.updateChangeCount()
    }
}
