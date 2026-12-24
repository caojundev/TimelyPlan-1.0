//
//  GoalReviewSnapshotFetcher.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/24.
//

import Foundation

/// 目标复盘当日快照获取器
///
/// 异步获取目标计划下所有目标任务在指定日期的记录变化量，按任务聚合成快照数组。
final class GoalReviewSnapshotFetcher {

    /// 异步获取指定目标计划在指定日期的快照
    /// - Parameters:
    ///   - goalPlan: 所属目标计划
    ///   - date: 复盘日期
    ///   - completion: 完成回调，返回当日快照数组（按任务排序，仅包含当日有净变化的任务）
    static func fetchSnapshots(for goalPlan: GoalPlan,
                               on date: Date = .now,
                               completion: @escaping ([GoalReview.Snapshot]) -> Void) {
        GoalRepository.fetchGoalTasks(of: goalPlan) { tasks in
            let tasks = tasks ?? []
            guard !tasks.isEmpty else {
                notifyOnMain {
                    completion([])
                }
                return
            }

            let fromDate = date.startOfDay()
            let toDate = date.endOfDay()
            let group = DispatchGroup()
            let lock = NSLock()
            var snapshotMap: [String: GoalReview.Snapshot] = [:]

            for task in tasks {
                group.enter()
                GoalRepository.fetchRecords(for: task,
                                            fromDate: fromDate,
                                            toDate: toDate) { records in
                    let amount = (records ?? []).reduce(Int64(0)) { $0 + $1.amount }
                    if amount != 0 {
                        let snapshot = GoalReview.Snapshot(colorHex: task.colorHex,
                                                           title: task.displayName,
                                                           amount: amount)
                        lock.lock()
                        snapshotMap[task.identifier] = snapshot
                        lock.unlock()
                    }
                    group.leave()
                }
            }

            group.notify(queue: .main) {
                let snapshots = tasks.compactMap { snapshotMap[$0.identifier] }
                completion(snapshots)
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
