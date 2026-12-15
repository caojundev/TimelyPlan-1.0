//
//  GoalDetailContentViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情内容视图控制器基类
///
/// 统一持有顶层传递的上下文，子类可按需访问配置与交互器。
class GoalDetailContentViewController: TPViewController {

    /// 构建上下文
    let context: GoalDetailContentContext

    init(context: GoalDetailContentContext) {
        self.context = context
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 列表配置
    var configuration: GoalListConfiguration {
        return context.configuration
    }

    /// 交互器
    var interactor: GoalPlanInteractor {
        return context.interactor
    }

    /// 嵌入容器的内容控制器只更新自身背景，不覆盖顶层导航栏外观
    override func themeDidChange() {
        updateBackgroundTheme()
    }
}
