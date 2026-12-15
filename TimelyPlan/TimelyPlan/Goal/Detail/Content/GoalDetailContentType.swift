//
//  GoalDetailContentType.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情内容类型（顶部选项卡）
enum GoalDetailContentType: Int, TPMenuRepresentable {
    case overview /// 概览
    case review   /// 复盘
    case task     /// 任务

    static func titles() -> [String] {
        return ["Overview", "Review", "Task"]
    }
}

/// 目标详情子内容视图控制器的构建上下文
///
/// 由顶层 `GoalDetailViewController` 创建并传递给各内容视图控制器，
/// 共享目标计划配置与交互器，避免子控制器直接依赖顶层控制器。
struct GoalDetailContentContext {

    /// 列表配置（目标计划 / 收件箱等）
    let configuration: GoalListConfiguration

    /// 目标计划交互器
    let interactor: GoalPlanInteractor

    /// 是否允许添加任务
    let canAddTask: () -> Bool

    /// 点击添加任务
    let onAddTask: () -> Void
}

extension GoalDetailContentType {

    /// 使用上下文构建对应的内容视图控制器
    func makeViewController(with context: GoalDetailContentContext) -> GoalDetailContentViewController {
        switch self {
        case .overview:
            return GoalDetailOverviewViewController(context: context)
        case .review:
            return GoalDetailReviewViewController(context: context)
        case .task:
            return GoalDetailTasksViewController(context: context)
        }
    }
}
