//
//  GoalReviewInfoFetcher.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/24.
//

import Foundation

/// 目标复盘当日信息获取器
///
/// 分别异步获取当日快照数组与专注时长，全部完成后组装成 `GoalReviewInfo` 返回。
final class GoalReviewInfoFetcher {

    /// 异步获取指定目标计划的当日复盘信息
    /// - Parameters:
    ///   - goalPlan: 所属目标计划
    ///   - date: 复盘日期
    ///   - completion: 完成回调，返回组装后的复盘信息
    static func fetchInfo(for goalPlan: GoalPlan,
                          on date: Date = .now,
                          completion: @escaping (GoalReviewInfo) -> Void) {
        let group = DispatchGroup()
        var snapshots: [GoalReview.Snapshot] = []
        var focusDuration: Duration = 0

        group.enter()
        GoalReviewSnapshotFetcher.fetchSnapshots(for: goalPlan, on: date) { result in
            snapshots = result
            group.leave()
        }

        group.enter()
        GoalReviewFocusDurationFetcher.fetchDuration(for: goalPlan, on: date) { duration in
            focusDuration = duration
            group.leave()
        }

        group.notify(queue: .main) {
            let info = GoalReviewInfo(snapshots: snapshots,
                                      focusDuration: focusDuration)
            completion(info)
        }
    }
}
