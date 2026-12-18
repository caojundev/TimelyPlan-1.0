//
//  GoalPlanOverviewSnapshot.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/16.
//

import Foundation

/// 目标计划概览快照
///
/// 视图层只读取这里的数据与格式化文案，不参与业务计算。
struct GoalPlanOverviewSnapshot {

    /// 开始日期
    let startDate: Date?

    /// 结束日期
    let endDate: Date?

    /// 目标完成进度，0...1
    let goalProgress: Double

    /// 时间进度，0...1
    let timeProgress: Double

    /// 计划持续天数
    let totalDays: Int

    /// 由目标进度与时间进度的差值判定出的状态
    let status: GoalSummaryStatus

    init(plan: GoalPlan) {
        let startDate = plan.startDate
        let endDate = plan.endDate

        let totalDays: Int
        if let startDate = startDate, let endDate = endDate {
            let span = endDate.timeIntervalSince(startDate)
            totalDays = max(Int((span / 86_400).rounded()), 0)
        } else {
            totalDays = 0
        }

        self.startDate = startDate
        self.endDate = endDate
        self.goalProgress = min(max(plan.progress, 0.0), 1.0)
        self.timeProgress = min(max(plan.timeProgress, 0.0), 1.0)
        self.totalDays = totalDays
        self.status = plan.summaryStatus
    }
}

// MARK: - 展示格式化

extension GoalPlanOverviewSnapshot {

    /// 目标完成进度文案，如「38%」
    var goalPercentText: String {
        return Self.percent(goalProgress)
    }

    /// 时间进度文案，如「48%」
    var timePercentText: String {
        return Self.percent(timeProgress)
    }

    /// 时间进度副文案，如「8月1日 - 12月31日 • 175天」
    /// - Note: 起止日期缺失时不显示。
    var timeSubtitle: String? {
        guard let startDate = startDate, let endDate = endDate else {
            return nil
        }

        let daysText = String(format: resGetString(totalDays > 1 ? "%ld days" : "%ld day"), totalDays)
        return "\(startDate.monthDayString) - \(endDate.monthDayString) • \(daysText)"
    }

    private static func percent(_ value: Double) -> String {
        return "\(Int((value * 100).rounded()))%"
    }
}
