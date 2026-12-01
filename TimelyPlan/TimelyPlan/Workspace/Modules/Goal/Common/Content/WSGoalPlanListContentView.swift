//
//  WSGoalPlanListContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/28.
//

import Foundation
import UIKit

// MARK: - 列表内容视图

/// 目标计划列表内容视图，各列表尺寸共用。
///
/// 单列纵向排列若干目标计划行，行高按最多展示条数均分；
/// 计划不足时不创建空白行，剩余区域留空。
class WSGoalPlanListContentView: WSGoalPlanRowsContentView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 8.0)
        
        /// 行间距
        static let rowSpacing: CGFloat = 4.0
    }
    
    override init(itemCount: Int, rowViewFactory: @escaping () -> WSGoalPlanRowView) {
        super.init(itemCount: itemCount, rowViewFactory: rowViewFactory)
        
        self.padding = Metrics.padding
        self.columnCount = 1
        self.rowSpacing = Metrics.rowSpacing
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 行视图
    override func didAddRowView(_ rowView: WSRowView, at index: Int) {
        super.didAddRowView(rowView, at: index)
        
        /// 列表不展示卡片底色
        rowView.normalBackColor = .clear
    }
}
