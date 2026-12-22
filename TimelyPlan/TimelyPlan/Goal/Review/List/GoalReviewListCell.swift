//
//  GoalReviewListCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/18.
//

import Foundation
import UIKit

/// 目标复盘列表单元格（暂不添加控件，仅用于测试列表数据绑定）
class GoalReviewListCell: TPBaseTableCell {
    
    /// 当前展示的复盘
    var review: GoalReview? {
        didSet {
            accessibilityLabel = review?.identifier
        }
    }
}
