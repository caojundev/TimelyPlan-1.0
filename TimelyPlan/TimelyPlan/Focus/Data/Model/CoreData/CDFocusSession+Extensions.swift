//
//  CDFocusSession+Extensions.swift
//  TimelyPlan
//
//  Created by caojun on 2026/3/23.
//

import Foundation

struct FocusSessionKey {
    static let identifier = "identifier"
    static let timerType = "timerType"
    static let timerID = "timerID"
    static let taskType = "taskType"
    static let taskID = "taskID"
    static let startDate = "startDate"
    static let endDate = "endDate"
    static let duration = "duration"
}

// MARK: - Predicate
extension CDFocusSession {
    
    // MARK: - Conditions
    /// 获取任务对应的条件数组
    static func taskConditions(for task: TaskRepresentable) -> [PredicateCondition] {
        let feature = task.feature
        let conditions: [PredicateCondition] = [
            (FocusSessionKey.taskType, .equal(feature.type.rawValue)),
            (FocusSessionKey.taskID, .equal(feature.identifier))
        ]
        
        return conditions
    }
    
    /// 获取多个任务对应的条件数组
    /// - Note: 单个任务时沿用原任务条件逻辑
    static func taskConditions(forTasks tasks: [TaskRepresentable]) -> [PredicateCondition] {
        if tasks.count == 1, let task = tasks.first {
            return taskConditions(for: task)
        }
        
        let identifiers = tasks.map { $0.feature.identifier }
        let condition: PredicateCondition = (FocusSessionKey.taskID, .belongsTo(identifiers))
        return [condition]
    }
    
    static func timerCondition(for timer: FocusTimer) -> PredicateCondition? {
        return (FocusSessionKey.timerID, .equal(timer.identifier))
    }
    
    static func excludeArchivedTimersCondition() -> PredicateCondition? {
        guard let identifiers = CDFocusTimer.getArchivedTimers()?.identifiers else {
            return nil
        }
        
        return (FocusSessionKey.timerID, .notBelongsTo(identifiers))
    }
    
    /// 获取开始日期在特定范围内的条件
    static func startDateCondition(fromDate: Date?, toDate: Date?) -> PredicateCondition? {
        if let fromDate = fromDate, let toDate = toDate {
            return (FocusSessionKey.startDate, .between(fromDate, toDate))
        } else if let fromDate = fromDate {
            return (FocusSessionKey.startDate, .greaterThanOrEqual(fromDate))
        } else if let toDate = toDate {
            return (FocusSessionKey.startDate, .lessThanOrEqual(toDate))
        } else {
            return nil
        }
    }
    
    // MARK: - Predicate
    /// 特定任务在日期范围内所有会话
    static func predicate(forTask task: TaskRepresentable? = nil,
                          timer: FocusTimer? = nil,
                          fromDate: Date?,
                          toDate: Date?,
                          includeArchivedTimer: Bool) -> NSPredicate {
        var tasks: [TaskRepresentable]?
        if let task = task {
            tasks = [task]
        }
        
        return predicate(forTasks: tasks,
                         timer: timer,
                         fromDate: fromDate,
                         toDate: toDate,
                         includeArchivedTimer: includeArchivedTimer)
    }
    
    /// 多个任务在日期范围内所有会话
    static func predicate(forTasks tasks: [TaskRepresentable]? = nil,
                          timer: FocusTimer? = nil,
                          fromDate: Date?,
                          toDate: Date?,
                          includeArchivedTimer: Bool) -> NSPredicate {
        var conditions = [PredicateCondition]()
        if let tasks = tasks, !tasks.isEmpty {
            conditions.append(contentsOf: taskConditions(forTasks: tasks))
        }
        
        if let timer = timer, let condition = timerCondition(for: timer) {
            conditions.append(condition)
        }
        
        if let startDateCondition = startDateCondition(fromDate: fromDate, toDate: toDate) {
            conditions.append(startDateCondition)
        }
        
        if !includeArchivedTimer {
            if let condition = excludeArchivedTimersCondition() {
                conditions.append(condition)
            }
        }
        
        return conditions.andPredicate()
    }
    
}

extension CDFocusSession {
    // MARK: - 获取会话
    /// 异步获取多个任务在特定时间区间所有会话数组
    static func fetchSessions(forTasks tasks: [TaskRepresentable]? = nil,
                              timer: FocusTimer? = nil,
                              fromDate: Date,
                              toDate: Date,
                              includeArchivedTimer: Bool,
                              completion: @escaping([CDFocusSession]?) -> Void) {
        let predicate = predicate(forTasks: tasks,
                                  timer: timer,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                  includeArchivedTimer: includeArchivedTimer)
        fetchAll(matching: predicate) { results in
            completion(results as? [CDFocusSession])
        }
    }
    
    /// 异步获取多个任务在日期范围内所有会话数组
    static func fetchSessions(forTasks tasks: [TaskRepresentable]? = nil,
                              timer: FocusTimer? = nil,
                              dateRange: DateRange,
                              includeArchivedTimer: Bool,
                              completion: @escaping([CDFocusSession]?) -> Void) {
        guard let fromDate = dateRange.startDate, let toDate = dateRange.endDate else {
            completion(nil)
            return
        }
        
        fetchSessions(forTasks: tasks,
                      timer: timer,
                      fromDate: fromDate,
                      toDate: toDate,
                      includeArchivedTimer: includeArchivedTimer,
                      completion: completion)
    }
    
    /// 获取按开始日期排序的专注会话
    static func fetchSessionsSortedByStartDate(forTask task: TaskRepresentable? = nil,
                                               timer: FocusTimer? = nil,
                                               fromDate: Date,
                                               toDate: Date,
                                               includeArchivedTimer: Bool,
                                               completion: @escaping([CDFocusSession]?) -> Void) {
        let predicate = predicate(forTask: task,
                                  timer: timer,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                  includeArchivedTimer: includeArchivedTimer)
        fetchAll(matching: predicate, sortBy: FocusSessionKey.startDate, ascending: true) { results in
            completion(results as? [CDFocusSession])
        }
    }
    
    /// 获取多个任务按开始日期排序的专注会话
    static func fetchSessionsSortedByStartDate(forTasks tasks: [TaskRepresentable]? = nil,
                                               timer: FocusTimer? = nil,
                                               fromDate: Date,
                                               toDate: Date,
                                               includeArchivedTimer: Bool,
                                               completion: @escaping([CDFocusSession]?) -> Void) {
        let predicate = predicate(forTasks: tasks,
                                  timer: timer,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                  includeArchivedTimer: includeArchivedTimer)
        fetchAll(matching: predicate, sortBy: FocusSessionKey.startDate, ascending: true) { results in
            completion(results as? [CDFocusSession])
        }
    }
    
    /// 异步获取日期当日所有专注会话
    static func fetchSessions(for date: Date, includeArchivedTimer: Bool, completion: @escaping([CDFocusSession]?) -> Void) {
        let dateRange = date.rangeOfThisDay()
        fetchSessions(dateRange: dateRange,
                      includeArchivedTimer: includeArchivedTimer,
                      completion: completion)
    }
    
    /// 获取特定标识对应的专注会话
    static func getSession(withIdentifier identifier: String) -> CDFocusSession? {
        let condition: PredicateCondition = (FocusSessionKey.identifier, .equal(identifier))
        let predicate = NSPredicate.predicate(with: condition)
        return getFirst(matching: predicate, in: .defaultContext)
    }
    
    /// 获取任务使用计时器在特定日期专注时长
    static func getSessionDuration(forTask task: TaskRepresentable? = nil,
                                   timer: FocusTimer? = nil,
                                   on date: Date) -> Int64 {
        let fromDate = date.startOfDay()
        let toDate = date.endOfDay()
        let predicate = predicate(forTask: task,
                                  timer: timer,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                  includeArchivedTimer: true)
        return totalDuration(with: predicate)
    }
    
    /// 获取计时器总专注时间
    static func getTotalDuration(for timer: FocusTimer? = nil) -> Int64 {
        let predicate = predicate(forTask: nil,
                                  timer: timer,
                                  fromDate: nil,
                                  toDate: nil,
                                  includeArchivedTimer: true)
        return totalDuration(with: predicate)
    }
    
    
    private static func totalDuration(with predicate: NSPredicate) -> Int64 {
        let duration = performAggregateOperation(function: .sum,
                                                 onAttribute: FocusSessionKey.duration,
                                                 withPredicate: predicate,
                                                 in: .defaultContext) as? Int64
        return duration ?? 0
    }
    
    /// 异步获取总专注时长
    static func fetchDuration(forTask task: TaskRepresentable? = nil,
                              timer: FocusTimer? = nil,
                              completion: @escaping(Int64) -> Void) {
        let predicate = predicate(forTask: task,
                                  timer: timer,
                                  fromDate: nil,
                                  toDate: nil,
                                  includeArchivedTimer: true)
        performAggregateOperation(function: .sum,
                                  onAttribute: FocusSessionKey.duration,
                                  withPredicate: predicate) { result in
            let duration = result as? Int64 ?? 0
            completion(duration)
        }
    }

    /// 异步获取多个任务的总专注时长
    static func fetchDuration(forTasks tasks: [TaskRepresentable],
                              completion: @escaping (Int64) -> Void) {
        fetchDuration(forTasks: tasks,
                      fromDate: nil,
                      toDate: nil,
                      completion: completion)
    }

    /// 异步获取多个任务在日期范围内的专注时长
    static func fetchDuration(forTasks tasks: [TaskRepresentable],
                              fromDate: Date?,
                              toDate: Date?,
                              completion: @escaping (Int64) -> Void) {
        guard !tasks.isEmpty else {
            completion(0)
            return
        }

        /// 单个任务沿用原任务条件逻辑，多个任务按任务标识集合查询
        let predicate = predicate(forTasks: tasks,
                                  timer: nil,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                  includeArchivedTimer: true)

        performAggregateOperation(function: .sum,
                                  onAttribute: FocusSessionKey.duration,
                                  withPredicate: predicate) { result in
            let duration = result as? Int64 ?? 0
            completion(duration)
        }
    }
}

// MARK: - 更新绑定的计时器和任务快照信息
extension CDFocusSession {
    
    static func updateTimerFeature(_ feature: TimerFeature,
                                   completion: @escaping(Bool) -> Void) {
        fecthSessions(timerID: feature.identifier) { sessions in
            guard let sessions = sessions, sessions.count > 0 else {
                completion(false)
                return
            }

            for session in sessions {
                session.timerSnapshotColorHex = feature.snapshotColorHex
                session.timerSnapshotName = feature.snapshotName
            }
            
            completion(true)
        }
    }
    
    static func updateTaskFeature(_ feature: TaskFeature,
                                  completion: @escaping(Bool) -> Void) {
        fecthSessions(taskType: feature.type, taskID: feature.identifier) { sessions in
            guard let sessions = sessions, sessions.count > 0 else {
                completion(false)
                return
            }

            for session in sessions {
                session.taskSnapshotName = feature.snapshotName
            }
            
            completion(true)
        }
    }
    
    private static func fecthSessions(timerID: String,
                                      completion: @escaping([CDFocusSession]?) -> Void) {
        let condition: PredicateCondition = (FocusSessionKey.timerID, .equal(timerID))
        let predicate = NSPredicate.predicate(with: condition)
        fetchAll(matching: predicate) { results in
            completion(results as? [CDFocusSession])
        }
    }
    
    private static func fecthSessions(taskType: TaskType,
                                      taskID: String,
                                      completion: @escaping([CDFocusSession]?) -> Void) {
        let conditions: [PredicateCondition] = [(FocusSessionKey.taskType, .equal(taskType.rawValue)),
                                                (FocusSessionKey.taskID, .equal(taskID))]
        let predicate = conditions.andPredicate()
        fetchAll(matching: predicate) { results in
            completion(results as? [CDFocusSession])
        }
    }
}


// MARK: - 编辑
extension CDFocusSession {
    
    /// 创建新记录
    static func newSession(with record: FocusRecord, isManual: Bool) -> CDFocusSession {
        let session = CDFocusSession.createEntity(in: .defaultContext)
        session.identifier = UUID().uuidString
        session.isManual = isManual
        session.update(with: record)
        return session
    }

    /// 根据记录更新会话
    func update(with record: FocusRecord) {
        if let feature = record.timerFeature {
            self.timerID = feature.identifier
            self.timerSnapshotName = feature.snapshotName
            self.timerSnapshotColorHex = feature.snapshotColorHex
        }
        
        if let feature = record.taskFeature {
            self.taskType = Int64(feature.type.rawValue)
            self.taskID = feature.identifier
            self.taskSnapshotName = feature.snapshotName
        }
        
        let timeline = record.timeline
        self.startDate = timeline.startDate
        self.endDate = timeline.endDate
        self.duration = Int64(timeline.focusInterval)
        self.score = Int64(record.score)
        self.note = record.note
        
        // 设置暂停信息
        if let pauseFragments = timeline.pauseTimeFragments {
            let pauseInfo = FocusPauseInfo(pauseFragments: pauseFragments)
            self.pauseInfoJSON = pauseInfo.jsonString()
        } else {
            self.pauseInfoJSON = nil
        }
    }
}

extension Array where Element == CDFocusSession {
    
    var sessions: [FocusSession] {
        return self.map { FocusSession(content: $0) }
    }
}
