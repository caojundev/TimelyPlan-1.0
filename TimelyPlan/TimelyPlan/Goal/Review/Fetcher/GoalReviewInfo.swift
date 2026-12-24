//
//  GoalReviewInfo.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/24.
//

import Foundation

/// 新建复盘所需的当日信息
struct GoalReviewInfo: Equatable {

    /// 当日快照数组
    var snapshots: [GoalReview.Snapshot] = []

    /// 专注时长（秒）
    var focusDuration: Duration = 0

    init(snapshots: [GoalReview.Snapshot] = [],
         focusDuration: Duration = 0) {
        self.snapshots = snapshots
        self.focusDuration = focusDuration
    }
}

extension GoalReviewInfo {

    /// 构建新建复盘的编辑模型
    /// - Parameters:
    ///   - goalPlan: 所属目标计划特征
    ///   - date: 复盘日期
    /// - Returns: 新建复盘编辑模型
    func makeEditingReview(goalPlan: GoalPlanFeature,
                           date: Date = .now) -> GoalEditingReview {
        var editingReview = GoalEditingReview()
        editingReview.creationDate = .now
        editingReview.reviewDate = date
        editingReview.goalPlan = goalPlan
        editingReview.snapshots = snapshots
        editingReview.focusDuration = focusDuration
        return editingReview
    }
}
