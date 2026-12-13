//
//  AppBadgeHabitProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/12.
//

import Foundation

/// 今日未完成习惯角标来源
final class AppBadgeHabitProvider: AppBadgeCountProvider,
                                   HabitTaskProcessorDelegate,
                                   HabitRecordProcessorDelegate {
    
    let identifier = "habit"
    
    var summaryTitle: String {
        return resGetString("Unfinished Habits Today")
    }
    
    /// 数据变更回调，由 AppBadgeManager 注入
    private var onChange: (() -> Void)?
    
    // MARK: - AppBadgeCountProvider
    func isEnabled(in config: AppBadgeConfig) -> Bool {
        return config.showsUncompletedHabits
    }
    
    func fetchCount(with config: AppBadgeConfig, completion: @escaping (Int) -> Void) {
        guard config.showsUncompletedHabits else {
            completion(0)
            return
        }
        
        HabitRepository.fetchScheduledPeriodItems(on: .now, includeSamples: false) { items in
            let count = (items ?? []).filter { $0.status(on: .now).isUnfinishedBadgeCountable }.count
            completion(count)
        }
    }
    
    func startObservingChanges(_ onChange: @escaping () -> Void) {
        self.onChange = onChange
        
        /// 任务增删改与打卡记录变化都会影响今日未完成习惯数
        HabitRepository.addUpdater(self, for: [.task, .record])
    }
    
    private func notifyChange() {
        onChange?()
    }
}

// MARK: - HabitTaskStatus
private extension HabitTaskStatus {
    
    /// 是否计入“未完成”角标
    ///
    /// 已完成、跳过、失败均视为当天已处理完毕，不计入角标；仅未开始与进行中计入
    var isUnfinishedBadgeCountable: Bool {
        switch self {
        case .notStarted, .inProgress:
            return true
        case .completed, .skipped(_), .failed(_):
            return false
        }
    }
}

// MARK: - HabitTaskProcessorDelegate
extension AppBadgeHabitProvider {
    
    func didChangeRemoteHabitTask(with results: EntityChangeResults<HabitTask>?) {
        notifyChange()
    }
    
    func didCreateHabitTask(_ task: HabitTask) {
        notifyChange()
    }
    
    func didUpdateHabitTask(_ task: HabitTask, with editingTask: HabitEditingTask) {
        notifyChange()
    }
    
    func didDeleteHabitTask(_ task: HabitTask) {
        notifyChange()
    }
    
    func didChangeArchivedState(for task: HabitTask) {
        notifyChange()
    }
}

// MARK: - HabitRecordProcessorDelegate
extension AppBadgeHabitProvider {
    
    func didChangeRemoteHabitRecord(with results: EntityChangeResults<HabitRecord>?) {
        notifyChange()
    }
    
    func didUpdateHabitRecord(_ record: HabitRecord,
                              for task: HabitTask,
                              on date: Date,
                              with change: HabitRecordChange) {
        notifyChange()
    }
    
    func didDeleteHabitRecords(for task: HabitTask?, in dateRange: DateRange) {
        notifyChange()
    }
}
