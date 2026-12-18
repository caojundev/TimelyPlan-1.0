//
//  FocusPresenter.swift
//  TimelyPlan
//
//  Created by caojun on 2024/4/21.
//

import Foundation

import UIKit

class FocusPresenter {

    static func showSheetMenu(for timer: FocusTimer) {
        let controller = FocusTimerInfoMenuController(timer: timer)
        controller.didSelectMenuActionType = { type in
            let menuProcessor = FocusUserTimerMenuProcessor()
            menuProcessor.performMenuAction(type, for: timer)
        }
        
        controller.showSheetMenu()
    }
    
    static func quickStartFocus(for task: TaskRepresentable) {
        let taskFeature = task.feature
        let startVC = FocusQuickStartViewController(editType: .pomodoro, taskFeature: taskFeature)
        startVC.didPickTimer = { timer in
            FocusPresenter.startFocus(with: timer,
                                      for: taskFeature,
                                      forceAutoStart: true)
        }
        
        startVC.didClickStatistics = {
            FocusPresenter.showStatistics(for: task)
        }
        
        startVC.didClickRecord = {
            FocusPresenter.showRecords(forTasks: [task],
                                       timer: nil,
                                       type: .week,
                                       date: .now)
        }
        
        startVC.popoverShowAsNavigationRoot()
    }
    
    /// 总览统计
    /// - Parameters:
    ///   - type: 统计粒度，默认按周
    ///   - date: 统计所在日期，默认当前
    static func showOverallStatistics(type: StatsType = .week, date: Date = .now) {
        let vc = FocusStatsOverallViewController(type: type, date: date)
        vc.showAsNavigationRoot()
    }
    
    /// 特定计时器统计
    static func showStatistics(for timer: FocusTimer) {
        let vc = FocusStatsSpecificViewController(timer: timer)
        vc.showAsNavigationRoot()
    }
    
    /// 特定任务统计
    static func showStatistics(for task: TaskRepresentable) {
        let vc = FocusStatsSpecificViewController(task: task)
        vc.showAsNavigationRoot()
    }
    
    /// 开始专注
    static func startFocus(with timer: FocusTimerRepresentable,
                           for task: TaskFeature? = nil,
                           forceAutoStart: Bool = false) {
        FocusTracker.shared.startFocus(with: timer,
                                       for: task,
                                       forceAutoStart: forceAutoStart)
    }
    
    /// 显示计时运行页面
    static func showTrackingViewControllerIfNeeded() {
        FocusTracker.shared.showTrackingViewControllerIfNeeded()
    }
    
    /// 显示时间线
    static func showTimeline() {
        let vc = FocusTimelineViewController()
        let navController = UINavigationController(rootViewController: vc)
        navController.show()
    }
    
    /// 手动添加记录
    static func addRecordManually() {
        let timerController = FocusUserTimerController()
        timerController.addRecordManually()
    }

    /// 显示已归档计时器
    static func showArchivedTimers() {
        let vc = FocusArchivedViewController()
        let navController = UINavigationController(rootViewController: vc)
        navController.show()
    }
    
    /// 显示记录
    static func showRecords(forTasks tasks: [TaskRepresentable]? = nil,
                            timer: FocusTimer? = nil,
                            type: StatsType = .week,
                            date: Date = .now) {
        let vc = FocusRecordsViewController(tasks: tasks, timer: timer, type: type, date: date)
        let navController = UINavigationController(rootViewController: vc)
        navController.show()
    }

    /// 显示设置视图控制器
    static func showSettings() {
        let vc = FocusSettingViewController()
        vc.showAsNavigationRoot()
    }
    
    // MARK: - 记录相关操作
    /// 确认删除记录
    static func confirmRecordDeletion(completion: @escaping(Bool) -> Void) {
        let deleteAction = TPAlertAction(type: .destructive, title: resGetString("Delete")) { action in
            completion(true)
        }
        /// 在 dismiss 后处理回调
        deleteAction.handleBeforeDismiss = false
        
        let cancelAction = TPAlertAction(type: .cancel, title: resGetString("Cancel")) { action in
            completion(false)
        }
        
        let message = resGetString("Sure to delete this focus record?")
        let alertController = TPAlertController(title: resGetString("Delete Record"),
                                                message: message,
                                                actions: [cancelAction, deleteAction])
        alertController.show()
    }
    
    /// 编辑记录
    static func editRecord(for session: FocusSession,
                           completion: ((FocusRecord) -> Void)? = nil,
                           deletionHandler: ((FocusSession) -> Void)? = nil) {
        let record = session.editingRecord
        let vc = FocusRecordEditViewController(record: record, editType: .modify)
        vc.didEndEditing = { record in
            if let completion = completion {
                completion(record)
            } else {
                // 默认更新行为
                FocusRepository.updateSession(session, with: record)
            }
        }
        
        vc.didConfirmDeletion = {
            if let deletionHandler = deletionHandler {
                deletionHandler(session)
            } else {
                // 默认删除行为
                FocusRepository.deleteSession(session)
            }
        }
        
        let navController = UINavigationController(rootViewController: vc)
        navController.show()
    }
    
    /// 手动添加记录
    static func addRecordManually(forTimer timer: FocusTimerRepresentable? = nil,
                                  task: TaskRepresentable? = nil) {
        /// 绑定默认番茄钟
        let timer = timer ?? FocusSystemPomodoroTimer()
        let record = FocusRecord(timerFeature: timer.feature, taskFeature: task?.feature)
        let vc = FocusRecordEditViewController(record: record)
        vc.didEndEditing = { record in
            FocusRepository.addSession(with: record, isManual: true)
        }
        
        vc.showAsNavigationRoot()
    }
    
    /// 根据默认开始和结束时间创建记录
    static func createRecord(startTime: Date, endTime: Date) {
        let interval = endTime.timeIntervalSince(startTime)
        let recordDuration = FocusRecordDuration(type: .focus, interval: interval)
        let timeline = FocusRecordTimeline(startDate: startTime,
                                           recordDurations: [recordDuration])
        let timer = FocusSystemPomodoroTimer()
        let record = FocusRecord(timerFeature: timer.feature, timeline: timeline)
        let vc = FocusRecordEditViewController(record: record)
        vc.didEndEditing = { record in
            FocusRepository.addSession(with: record, isManual: true)
        }
        
        vc.showAsNavigationRoot()
    }

    /// 创建新计时器
    static func createNewTimer(with editingTimer: FocusEditingTimer? = nil) {
        let controller = FocusUserTimerController()
        controller.createNewTimer(with: editingTimer)
    }
}
