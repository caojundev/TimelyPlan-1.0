//
//  GoalReviewListCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/18.
//

import Foundation
import UIKit

/// 目标复盘列表单元格
class GoalReviewListCell: TPCollectionCell {

    /// 复盘卡片视图
    let cardView = GoalReviewCardView()

    /// 卡片布局对象，包含复盘数据以及布局信息
    var layout: GoalReviewCardInfoLayout? {
        didSet {
            cardView.layout = layout
        }
    }

    override func setupContentSubviews() {
        super.setupContentSubviews()
        contentView.addSubview(cardView)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        cardView.frame = contentView.bounds
    }
}
