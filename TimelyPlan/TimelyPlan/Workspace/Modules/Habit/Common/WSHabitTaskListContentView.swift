//
//  WSHabitTaskListContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/26.
//

import Foundation
import UIKit

// MARK: - 内容视图

/// 习惯任务列表内容视图。
///
/// 单列纵向排列若干习惯任务行，行高按最多展示条数均分；
/// 实际条数不足时不创建空白行。
class WSHabitTaskListContentView: WSRowListView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 4.0)
        
        /// 行间距
        static let rowSpacing: CGFloat = 0.0
    }
    
    /// 最多展示的习惯任务数目，决定行高
    private let maximumItemCount: Int
    
    /// 最大行数，行高按该数目均分
    private var maximumRowCount: Int {
        let columns = max(columnCount, 1)
        return max(Int(ceil(Double(maximumItemCount) / Double(columns))), 1)
    }
    
    // MARK: - 初始化
    init(itemCount: Int) {
        self.maximumItemCount = max(itemCount, 0)
        super.init(frame: .zero)
        
        self.padding = Metrics.padding
        self.columnCount = 1
        self.rowCount = 0
        self.rowSpacing = Metrics.rowSpacing
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 行视图
    override func makeRowView(at index: Int) -> WSRowView {
        return WSHabitTaskRowView()
    }
    
    override func didAddRowView(_ rowView: WSRowView, at index: Int) {
        guard let rowView = rowView as? WSHabitTaskRowView else {
            return
        }
        
        /// 列表不展示卡片底色，行本身响应点击
        rowView.normalBackColor = .clear
        rowView.didSelectTaskHandler = { [weak self] dataItem in
            guard let self = self else {
                return
            }
            
            self.interactor?.performAction(with: dataItem)
        }
    }
    
    // MARK: - 布局
    /// 行高按最大行数均分，实际行数不足时剩余区域留空
    override func itemLayoutFrame(at index: Int) -> CGRect {
        let layoutFrame = rowsLayoutFrame
        let columns = max(columnCount, 1)
        let rows = maximumRowCount
        let itemWidth = max((layoutFrame.width - columnSpacing * CGFloat(columns - 1)) / CGFloat(columns), 0.0)
        let itemHeight = max((layoutFrame.height - rowSpacing * CGFloat(rows - 1)) / CGFloat(rows), 0.0)
        let column = index % columns
        let row = index / columns
        
        return CGRect(x: layoutFrame.minX + CGFloat(column) * (itemWidth + columnSpacing),
                      y: layoutFrame.minY + CGFloat(row) * (itemHeight + rowSpacing),
                      width: itemWidth,
                      height: itemHeight)
    }
    
    // MARK: - 渲染
    override func update(with dataItem: WSPluginDataItem?) {
        /// 行数取实际条数，不创建空白行
        let items = (dataItem as? WSHabitTasksDataItem)?.items ?? []
        let columns = max(columnCount, 1)
        rowCount = items.isEmpty ? 0 : Int(ceil(Double(items.count) / Double(columns)))
        super.update(with: dataItem)
        
        for (index, rowView) in rowViews.enumerated() {
            rowView.isHidden = index >= items.count
            (rowView as? WSHabitTaskRowView)?.update(with: items[safe: index])
        }
    }
}
