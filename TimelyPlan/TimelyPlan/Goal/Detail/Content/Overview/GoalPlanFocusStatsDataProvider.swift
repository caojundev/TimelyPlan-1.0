//
//  GoalPlanFocusStatsDataProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/16.
//

import Foundation

/// 目标计划专注时长数据提供者
///
/// 异步获取目标计划下所有目标任务的总专注时长，并监听专注会话变化自动刷新。
final class GoalPlanFocusStatsDataProvider: FocusSessionProcessorDelegate {

    /// 专注时长更新回调，参数为计划下所有任务的总专注时长（秒）
    var onDurationChanged: ((Int64) -> Void)?

    /// 目标计划
    var goalPlan: GoalPlan

    /// 当前目标计划下的任务数组
    private(set) var tasks: [TaskRepresentable] = []

    /// 请求管理，用于丢弃过期请求的结果
    private let requestManager = TPRequestManager()

    // MARK: - 初始化

    init(goalPlan: GoalPlan) {
        self.goalPlan = goalPlan
        FocusRepository.addUpdater(self, for: [.session])
    }

    // MARK: - 获取时长

    /// 异步获取目标计划下所有任务的总专注时长
    func fetchDuration() {
        let requestID = requestManager.executeRequest()
        let goalPlan = self.goalPlan
        GoalRepository.fetchGoalTasks(of: goalPlan) { [weak self] tasks in
            guard let self = self,
                  self.requestManager.shouldProceed(with: requestID) else {
                return
            }

            let tasks = (tasks ?? []).map { $0 as TaskRepresentable }
            self.tasks = tasks

            guard !tasks.isEmpty else {
                self.notifyDurationChanged(0, requestID: requestID)
                return
            }

            FocusRepository.fetchDuration(forTasks: tasks) { [weak self] duration in
                guard let self = self,
                      self.requestManager.shouldProceed(with: requestID) else {
                    return
                }

                self.notifyDurationChanged(duration, requestID: requestID)
            }
        }
    }

    /// 通知时长变化（保证在主线程且仅处理最新请求）
    private func notifyDurationChanged(_ duration: Int64, requestID: UUID) {
        let handler = { [weak self] in
            guard let self = self,
                  self.requestManager.shouldProceed(with: requestID) else {
                return
            }

            self.onDurationChanged?(duration)
        }

        if Thread.isMainThread {
            handler()
        } else {
            DispatchQueue.main.async(execute: handler)
        }
    }

    // MARK: - FocusSessionProcessorDelegate

    func didAddFocusSessions(_ sessions: [FocusSession]) {
        guard sessions.contains(where: isRelated(_:)) else {
            return
        }

        fetchDuration()
    }

    func didUpdateFocusSession(_ session: FocusSession) {
        guard isRelated(session) else {
            return
        }

        fetchDuration()
    }

    func didDeleteFocusSession(_ session: FocusSession) {
        guard isRelated(session) else {
            return
        }

        fetchDuration()
    }

    // MARK: - 判断

    /// 会话是否属于当前目标计划下的任务
    private func isRelated(_ session: FocusSession) -> Bool {
        guard let taskID = session.taskID else {
            return false
        }

        return tasks.contains { $0.feature.identifier == taskID }
    }
}
