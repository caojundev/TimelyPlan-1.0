//
//  HabitRepository.swift
//  TimelyPlan
//
//  Created by caojun on 2026/3/5.
//

import Foundation
import CoreData

struct HabitUpdaterOption: OptionSet {
    
    let rawValue: Int
    
    /// 任务
    static let task = HabitUpdaterOption(rawValue: 1 << 1)
    
    /// 记录
    static let record = HabitUpdaterOption(rawValue: 2 << 1)
    
    /// 所有
    static let all: HabitUpdaterOption = [.task, .record]
}

final class HabitRepository {

    // MARK: - Singleton

    static let shared = HabitRepository()

    private init() {}

    // MARK: - Internal Dependencies

    private static let taskManager = HabitTaskManager()
    private static let periodItemFetcher = HabitPeriodItemFetcher()
    private static let recordProcessor = HabitRecordProcessor()

    // MARK: - 注册远程数据变更
    private static var isRemoteChangeObserved = false
    private static func observeRemoteChangeIfNeeded() {
        if isRemoteChangeObserved {
            return
        }
        
        isRemoteChangeObserved = true
        HandyRecord.observeRemoteChange { changeInfo in
            let entityNames = changeInfo.entityNames
            if entityNames.contains(.habitTask) {
                taskManager.updater.didChangeRemoteHabitTask(with: changeInfo.extractHabitTask())
            }

            if entityNames.contains(.habitRecord) {
                recordProcessor.updater.didChangeRemoteHabitRecord(with: changeInfo.extractHabitRecord())
            }
        }
    }
    
    // MARK: - 添加处理更新器
    /// 添加更新器代理对象
    static func addUpdater(_ updater: AnyObject, for option: HabitUpdaterOption = .all) {
        observeRemoteChangeIfNeeded()
        if option.contains(.task) {
            taskManager.updater.addDelegate(updater)
        }
        
        if option.contains(.record) {
            recordProcessor.updater.addDelegate(updater)
        }
    }

    // MARK: Period Items
    static func fetchNotifiablePeriodItems(completion: @escaping ([HabitPeriodItem]) -> Void) {
        taskManager.fetchNotifiableTasks { tasks in
            guard let tasks = tasks else {
                completion([])
                return
            }
            
            let period = HabitDatePeriod(date: .now, mode: .day)
            periodItemFetcher.fetchPeriodItems(
                for: tasks,
                in: period,
                includeSamples: false,
                completion: completion)
        }
    }
    
    static func fetchScheduledPeriodItems(
        on date: Date = .now,
        includeSamples: Bool = false,
        completion: @escaping ([HabitPeriodItem]?) -> Void
    ) {
        let activeTasks = taskManager.getActiveTasks()
        periodItemFetcher.fetchScheduledPeriodItems(
            for: activeTasks,
            on: date,
            includeSamples: includeSamples,
            completion: completion
        )
    }

    static func fetchScheduledPeriodItems(
        in period: HabitDatePeriod,
        includeSamples: Bool = false,
        completion: @escaping ([HabitPeriodItem]) -> Void
    ) {
        let activeTasks = taskManager.getActiveTasks()
        periodItemFetcher.fetchScheduledPeriodItems(
            for: activeTasks,
            in: period,
            includeSamples: includeSamples,
            completion: completion
        )
    }

    static func fetchPeriodItems(
        in period: HabitDatePeriod,
        includeSamples: Bool = false,
        completion: @escaping ([HabitPeriodItem]) -> Void
    ) {
        let activeTasks = taskManager.getActiveTasks()
        periodItemFetcher.fetchPeriodItems(
            for: activeTasks,
            in: period,
            includeSamples: includeSamples,
            completion: completion
        )
    }
    
    /// 根据标识数组异步批量获取指定时间段的习惯记录，一次查询取出全部记录，按传入顺序返回
    static func fetchPeriodItems(
        for taskIdentifiers: [String],
        in period: HabitDatePeriod,
        includeSamples: Bool = false,
        completion: @escaping ([HabitPeriodItem]?) -> Void
    ) {
        guard !taskIdentifiers.isEmpty else {
            completion(nil)
            return
        }
        
        taskManager.fetchActiveTasks { tasks in
            let tasksByIdentifier = Dictionary((tasks ?? []).map { ($0.identifier, $0) },
                                               uniquingKeysWith: { first, _ in first })
            let selectedTasks = taskIdentifiers.compactMap { tasksByIdentifier[$0] }
            guard !selectedTasks.isEmpty else {
                completion(nil)
                return
            }
            
            periodItemFetcher.fetchPeriodItems(
                for: selectedTasks,
                in: period,
                includeSamples: includeSamples
            ) { periodItems in
                completion(periodItems)
            }
        }
    }
    
    /// 根据标识数组异步批量获取指定日期的习惯记录，一次查询取出全部记录，按传入顺序返回
    static func fetchPeriodItems(
        for taskIdentifiers: [String],
        on date: Date = .now,
        includeSamples: Bool = false,
        completion: @escaping ([HabitPeriodItem]?) -> Void
    ) {
        let period = HabitDatePeriod(date: date, mode: .day)
        fetchPeriodItems(for: taskIdentifiers,
                         in: period,
                         includeSamples: includeSamples,
                         completion: completion)
    }

    static func fetchPeriodItem(
        for task: HabitTask,
        in period: HabitDatePeriod,
        includeSamples: Bool = false,
        completion: @escaping (HabitPeriodItem) -> Void
    ) {
        periodItemFetcher.fetchPeriodItem(
            for: task,
            in: period,
            includeSamples: includeSamples,
            completion: completion
        )
    }
    
    static func getPeriodItem(for task: HabitTask, on date: Date) -> HabitPeriodItem {
        let period = HabitDatePeriod(date: date, mode: .day)
        let result = periodItemFetcher.getPeriodItem(for: task,
                                                        in: period,
                                                        includeSamples: false)
        
        return result
    }
    
    static func fetchPeriodItem(for taskIdentifier: String,
                                on date: Date,
                                completion: @escaping (HabitPeriodItem?) -> Void
    ) {
        guard let task = taskManager.getTask(with: taskIdentifier) else {
            completion(nil)
            return
        }
        
        let period = HabitDatePeriod(date: date, mode: .day)
        periodItemFetcher.fetchPeriodItem(
            for: task,
            in: period,
            includeSamples: false,
            completion: completion
        )
    }
    
    static func fetchReportPeriodItems(
        in period: HabitDatePeriod,
        includeArchived: Bool,
        includeSamples: Bool = false,
        completion: @escaping ([HabitPeriodItem]) -> Void
    ) {
        let tasks: [HabitTask] = includeArchived
        ? taskManager.getAllTasks()
        : taskManager.getActiveTasks()

        periodItemFetcher.fetchScheduledPeriodItems(
            for: tasks,
            in: period,
            includeSamples: includeSamples,
            completion: completion
        )
    }

    // MARK: Task Queries
    /// 获取日历事项任务
    static func fetchCalendarEventTasks(in range: DateInterval,
                                        completion: @escaping([HabitTask]?) -> Void) {
        taskManager.fetchCalendarEventTasks(in: range, completion: completion)
    }
    
    /// 获取我的一天事项任务
    static func fetchMyDayEventTasks(in range: DateInterval,
                                     completion: @escaping([HabitTask]?) -> Void) {
        taskManager.fetchMyDayEventTasks(in: range, completion: completion)
    }

    static func searchActiveTasks(containText text: String, completion: @escaping ([HabitTask]?) -> Void) {
        taskManager.searchActiveTasks(containText: text,
                                             completion: completion)
    }

    static func fetchActiveTasks(completion: @escaping ([HabitTask]?) -> Void) {
        taskManager.fetchActiveTasks(completion: completion)
    }

    static func fetchArchivedTasks(completion: @escaping ([HabitTask]?) -> Void) {
        taskManager.fetchArchivedTasks(completion: completion)
    }

    static func getTask(with identifier: String) -> HabitTask? {
        return taskManager.getTask(with: identifier)
    }
        
    static func activeTasks() -> [HabitTask] {
        taskManager.getActiveTasks()
    }

    static var hasArchivedTask: Bool {
        return archivedTasksCount() != 0
    }

    static func archivedTasks() -> [HabitTask] {
        taskManager.getArchivedTasks()
    }

    static func archivedTasksCount() -> Int {
        taskManager.getArchivedTasksCount()
    }

    // MARK: Task Mutations

    static func createTask(with editingTask: HabitEditingTask) {
        taskManager.createTask(with: editingTask)
    }

    static func updateTask(_ task: HabitTask, isAddedToMyDay: Bool) {
        var editingTask = task.editingTask
        guard editingTask.isAddedToMyDay != isAddedToMyDay else {
            return
        }
        
        editingTask.isAddedToMyDay = isAddedToMyDay
        taskManager.updateTask(task, with: editingTask)
    }
    
    static func updateTask(_ task: HabitTask, with editingTask: HabitEditingTask) {
        taskManager.updateTask(task, with: editingTask)
    }

    static func deleteTask(_ task: HabitTask) {
        taskManager.deleteTask(task)
    }

    static func reorderTask(in tasks: [HabitTask], fromIndex: Int, toIndex: Int) {
        taskManager.reorderTask(in: tasks, fromIndex: fromIndex, toIndex: toIndex)
    }

    static func setArchived(_ isArchived: Bool, for task: HabitTask) {
        taskManager.setArchived(isArchived, for: task)
    }
}

// MARK: - 记录处理
typealias HabitGroupedDailyItems = [Int32: [HabitDailyItem]]

extension HabitRepository {

    static func fetchRecord(for task: HabitTask,
                            on date: Date,
                            completion: @escaping (HabitRecord?) -> Void) {
        CDHabitRecord.fetchRecord(for: task, on: date) { result in
            guard let result = result else {
                completion(nil)
                return
            }

            completion(HabitRecord(content: result))
        }
    }
    
    static func fetchDailyItemsGroupedByDay(in dateRange: DateRange,
                                            includeSamples: Bool = false,
                                            completion: @escaping (HabitGroupedDailyItems?) -> Void) {
        CDHabitRecord.fetchDailyItemsGroupedByDay(in: dateRange,
                                                  includeSamples: includeSamples,
                                                  completion: completion)
    }
    
    // MARK: Record Mutations

    /// 完成所有
    static func completeAll(for task: HabitTask, on date: Date) {
        recordProcessor.completeAll(for: task, on: date)
    }

    static func updateRecord(
        amount: Int64,
        inputType: HabitRecordInputType,
        for task: HabitTask,
        on date: Date
    ) {
        recordProcessor.updateRecord(amount: amount, inputType: inputType, for: task, on: date)
    }

    /// 添加或更改备注
    static func addLog(_ logInfo: HabitRecordLogInfo?, for task: HabitTask, on date: Date) {
        recordProcessor.addLog(logInfo, for: task, on: date)
    }

    /// 跳过今天
    static func skip(with tag: ReasonTag, for task: HabitTask, on date: Date) {
        recordProcessor.skip(with: tag, for: task, on: date)
    }

    /// 取消跳过
    static func cancelSkip(for task: HabitTask, on date: Date) {
        recordProcessor.cancelSkip(for: task, on: date)
    }

    /// 标记为失败
    static func markAsFail(with tag: ReasonTag, for task: HabitTask, on date: Date) {
        recordProcessor.markAsFail(with: tag, for: task, on: date)
    }

    /// 取消失败
    static func cancelFail(for task: HabitTask, on date: Date) {
        recordProcessor.cancelFail(for: task, on: date)
    }

    /// 重置今日
    static func resetToday(of date: Date, for task: HabitTask) {
        recordProcessor.resetToday(of: date, for: task)
    }

    static func deleteRecords(in dateRange: DateRange) {
        recordProcessor.deleteRecords(in: dateRange)
    }
}
