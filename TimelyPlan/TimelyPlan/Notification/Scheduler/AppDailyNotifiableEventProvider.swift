//
//  AppDailyNotifiableEventProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

import Foundation

// MARK: - LocalNotifiable

extension AppDailyNotificationEvent: LocalNotifiable {
    
    var taskIdentifier: String {
        return "app_daily_\(date.dayIntegerKey)"
    }
    
    func getNotificationConfigs() -> [TaskNotificationConfig] {
        guard let alarmDates = reminder.alarmDates(for: date) else {
            return []
        }
        
        let title = date.yearMonthDayWeekdaySymbolString(style: .short,
                                                         omitYear: true,
                                                         showRelativeDate: false,
                                                         slashFormatted: false)
        let body = notificationBody
        let notificationSound = sound?.toUNNotificationSound
        let userInfo: [String: Any] = [TaskNotificationKey.taskType: TaskNotificationType.appDaily.rawValue,
                                       TaskNotificationKey.taskIdentifier: taskIdentifier]
        
        return alarmDates.map { alarmDate in
            return TaskNotificationConfig(taskIdentifier: taskIdentifier,
                                         title: title,
                                         body: body,
                                         triggerDate: alarmDate,
                                         sound: notificationSound,
                                         userInfo: userInfo)
        }
    }
    
    /// 通知内容
    private var notificationBody: String {
        let tasks = todoTasks ?? []
        guard !tasks.isEmpty else {
            return resGetString("No Tasks Today")
        }
        
        let dayStart = date.startOfDay()
        var todayCount = 0
        var overdueCount = 0
        for task in tasks {
            guard let dueDate = task.dueDate else {
                continue
            }
            
            if dueDate < dayStart {
                overdueCount += 1
            } else {
                todayCount += 1
            }
        }
        
        /// 数目为 0 的不显示
        var strings = [String]()
        if todayCount > 0 {
            strings.append(String(format: resGetString("Today's To-Dos: %ld"), todayCount))
        }
        
        if overdueCount > 0 {
            strings.append(String(format: resGetString("Overdue: %ld"), overdueCount))
        }
        
        guard !strings.isEmpty else {
            return resGetString("No Tasks Today")
        }
        
        return strings.joined(separator: ", ")
    }
}

// MARK: - 应用每日通知提供者

class AppDailyNotifiableEventProvider: LocalNotifiableTaskProvider {
    
    /// 通知任务改变代理
    weak var delegate: LocalNotifiableTaskChangeDelegate?
    
    /// 最多通知日期数目
    private static let maximumDatesCount = 3
    
    /// 待通知日期范围（从今天起的天数）
    private static let notificationDaysCount = 7
    
    /// 任务数组
    private var results: [LocalNotifiable] = []
    
    /// 是否需要刷新任务
    private var needsRefresh = true
    
    /// 结果缓存对应的日期
    private var cachedDay: Date?
    
    private let requestManager = TPRequestManager()
    
    init() {
        /// 添加通知设置监听
        AppSetting.shared.addObserver(self, forKey: .notificationConfig)
        /// 添加任务处理监听
        TodoRepository.addUpdater(self, for: .task)
    }
    
    func setNeedsRefresh() {
        needsRefresh = true
    }
    
    func fetchNotifiableTasks(completion: @escaping ([LocalNotifiable]) -> Void) {
        /// 跨天后待通知日期会变化，需要重新计算
        let today = Date().startOfDay()
        guard needsRefresh || cachedDay != today else {
            completion(results)
            return
        }
        
        let setting = AppSetting.shared.notificationConfig
        guard setting.shouldRemind ?? false,
              let reminder = setting.reminder,
              reminder.hasAlarm else {
            resetResults()
            completion([])
            return
        }
        
        let dates = notificationDates(with: setting)
        guard !dates.isEmpty else {
            resetResults()
            completion([])
            return
        }
        
        /// 重新获取
        let requestID = requestManager.executeRequest()
        let resultsLock = NSLock()
        var events = [Date: AppDailyNotificationEvent]()
        let group = DispatchGroup()
        let includeOverdue = setting.includeOverdue ?? true
        let sound = setting.sound
        for date in dates {
            group.enter()
            TodoRepository.fetchUncompletedTasks(on: date,
                                                 includeOverdue: includeOverdue) { tasks in
                let event = AppDailyNotificationEvent(date: date,
                                                      reminder: reminder,
                                                      sound: sound,
                                                      todoTasks: tasks)
                resultsLock.lock()
                events[date] = event
                resultsLock.unlock()
                group.leave()
            }
        }
        
        group.notify(queue: .main) { [weak self] in
            guard let self = self, self.requestManager.shouldProceed(with: requestID) else {
                completion([])
                return
            }
            
            resultsLock.lock()
            let orderedEvents = dates.compactMap { events[$0] }
            resultsLock.unlock()
            
            self.needsRefresh = false
            self.cachedDay = Date().startOfDay()
            self.results = orderedEvents.map { $0 as LocalNotifiable }
            completion(self.results)
        }
    }
    
    // MARK: - 待通知日期
    
    /// 根据通知设置计算从今天开始 7 天内的待通知日期
    private func notificationDates(with setting: AppNotificationConfig) -> [Date] {
        let weekdays = setting.weekdays ?? AppNotificationConfig.defaultWeekdays
        guard !weekdays.isEmpty else {
            return []
        }
        
        let skipChineseHolidays = setting.skipChineseHolidays ?? false
        let today = Date().startOfDay()
        var dates = [Date]()
        for offset in 0..<Self.notificationDaysCount {
            guard let date = today.dateByAddingDays(offset) else {
                continue
            }
            
            /// 过滤未勾选的周中的天
            guard weekdays.contains(Weekday(date: date)) else {
                continue
            }
            
            /// 跳过中国法定节假日
            if skipChineseHolidays,
               TPHolidayScheduler.shared.state(for: date) == .onHoliday {
                continue
            }
            
            dates.append(date)
        }
        
        return Array(dates.prefix(Self.maximumDatesCount))
    }
    
    private func resetResults() {
        needsRefresh = false
        cachedDay = Date().startOfDay()
        results = []
    }
}

// MARK: - SettingAgentObserver

extension AppDailyNotifiableEventProvider: SettingAgentObserver {
    
    func settingAgentDidChangeValue(for keyName: String) {
        guard keyName == AppSetting.Key.notificationConfig.name else {
            return
        }
        
        setNeedsRefresh()
        delegate?.localNotifiableTaskDidChange()
    }
}

// MARK: - TodoTaskProcessorDelegate

extension AppDailyNotifiableEventProvider: TodoTaskProcessorDelegate {
    
    func didChangeRemoteTodoTask(with results: EntityChangeResults<TodoTask>?) {
        refreshIfNeeded()
    }
    
    func didImportTodoTasks(_ tasks: [TodoTask], to list: TodoList?) {
        refreshIfNeeded()
    }
    
    func didCreateTodoTask(_ task: TodoTask) {
        refreshIfNeeded()
    }
    
    func didCreateRepeatTodoTasks(_ repeatTasks: [TodoTask], updatedTasks: [TodoTask]) {
        refreshIfNeeded()
    }
    
    func didUpdateTodoTask(_ task: TodoTask, with change: TodoTaskChange) {
        if shouldRefresh(with: change) {
            refreshIfNeeded()
        }
    }
    
    func didUpdateTodoTasks(with changeInfos: [TodoTaskChangeInfo]) {
        let shouldRefresh = changeInfos.anySatisfy { self.shouldRefresh(with: $0.change) }
        if shouldRefresh {
            refreshIfNeeded()
        }
    }
    
    func didMoveTodoTasksToTrash(_ tasks: [TodoTask]) {
        refreshIfNeeded()
    }
    
    func didRestoreTrashTodoTasks(_ tasks: [TodoTask]) {
        refreshIfNeeded()
    }
    
    func didDeleteTodoTasks(_ tasks: [TodoTask]) {
        refreshIfNeeded()
    }
    
    // MARK: - 辅助
    
    private func shouldRefresh(with change: TodoTaskChange) -> Bool {
        switch change {
        case .name, .completed, .schedule:
            return true
        default:
            return false
        }
    }
    
    private func refreshIfNeeded() {
        setNeedsRefresh()
        delegate?.localNotifiableTaskDidChange()
    }
}
