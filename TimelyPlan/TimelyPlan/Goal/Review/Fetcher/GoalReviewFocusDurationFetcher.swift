//
//  GoalReviewFocusDurationFetcher.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/24.
//

import Foundation

/// 目标复盘专注时长获取器
///
/// 异步获取目标计划下所有目标任务在指定日期的专注时长。
final class GoalReviewFocusDurationFetcher {

    /// 异步获取指定目标计划下所有任务在指定日期的专注时长
    /// - Parameters:
    ///   - goalPlan: 所属目标计划
    ///   - date: 复盘日期
    ///   - completion: 完成回调，返回当日专注时长（秒）
    static func fetchDuration(for goalPlan: GoalPlan,
                              on date: Date = .now,
                              completion: @escaping (Duration) -> Void) {
        GoalRepository.fetchGoalTasks(of: goalPlan) { tasks in
            let tasks = (tasks ?? []).map { $0 as TaskRepresentable }
            guard !tasks.isEmpty else {
                notifyOnMain {
                    completion(0)
                }
                return
            }

            FocusRepository.fetchDuration(forTasks: tasks,
                                          dateRange: date.rangeOfThisDay()) { duration in
                notifyOnMain {
                    completion(Duration(duration))
                }
            }
        }
    }

    /// 保证在主线程执行回调
    private static func notifyOnMain(_ handler: @escaping () -> Void) {
        if Thread.isMainThread {
            handler()
        } else {
            DispatchQueue.main.async(execute: handler)
        }
    }
}
