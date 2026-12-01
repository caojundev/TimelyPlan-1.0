//
//  WSHabitSmallGridContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/27.
//

import Foundation
import UIKit

// MARK: - 内容视图

/// 习惯·小·网格的内容视图。按列等分展示习惯图标，实际条数不足时不创建空白卡片。
class WSHabitSmallGridContentView: WSRowListView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 8.0)
        
        /// 图标间距
        static let spacing: CGFloat = 8.0
    }
    
    /// 最多展示的习惯任务数目，决定图标尺寸
    private let maximumItemCount: Int
    
    /// 最大行数，图标高度按该数目均分
    private var maximumRowCount: Int {
        let columns = max(columnCount, 1)
        return max(Int(ceil(Double(maximumItemCount) / Double(columns))), 1)
    }
    
    init(itemCount: Int, columnCount: Int) {
        self.maximumItemCount = max(itemCount, 0)
        super.init(frame: .zero)
        
        let columns = min(max(columnCount, 1), max(itemCount, 1))
        self.padding = Metrics.padding
        self.columnCount = columns
        self.rowCount = 0
        self.rowSpacing = Metrics.spacing
        self.columnSpacing = Metrics.spacing
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 行视图
    override func makeRowView(at index: Int) -> WSRowView {
        return WSHabitSmallGridRowView()
    }
    
    override func didAddRowView(_ rowView: WSRowView, at index: Int) {
        guard let rowView = rowView as? WSHabitSmallGridRowView else {
            return
        }
        
        rowView.didSelectTaskHandler = { [weak self] dataItem in
            self?.interactor?.performAction(with: dataItem)
        }
    }
    
    // MARK: - 布局
    /// 图标尺寸按最大行数均分，实际条数不足时剩余区域留空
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
            /// 最后一行可能多出空位，隐藏空位避免出现空白卡片
            rowView.isHidden = index >= items.count
            (rowView as? WSHabitSmallGridRowView)?.update(with: items[safe: index])
        }
    }
}
