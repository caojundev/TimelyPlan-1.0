//
//  GoalDetailOverviewViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情「概览」内容视图控制器（占位调试）
class GoalDetailOverviewViewController: GoalDetailContentViewController {

    override var themeBackgroundColor: UIColor? {
        /// 调试背景色，便于区分选项卡
        return .systemBlue.withAlphaComponent(0.2)
    }
}
