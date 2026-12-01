//
//  WSHabitTaskGridContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/26.
//

import Foundation
import UIKit

// MARK: - 网格内容视图

/// 习惯任务网格内容视图，各网格尺寸共用。
///
/// 按列数等分排列习惯任务卡片，卡片尺寸按最多展示条数均分，卡片底色与圆角由行视图的
/// `WSRowView` 外观属性提供；实际条数不足时不创建空白卡片。
class WSHabitTaskGridContentView: WSRowListView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 8.0)
        
        /// 卡片间距
        static let spacing: CGFloat = 8.0
        
        /// 卡片圆角
        static let cornerRadius: CGFloat = 12.0
        
        /// 卡片内边距
        static let contentInsets = UIEdgeInsets(left: 12.0, right: 8.0)
        
        /// 卡片底色
        static let backColor = Color(light: 0x000000, 0.05, dark: 0xFFFFFF, 0.10)
        
        /// 卡片按下底色
        static let highlightedBackColor = Color(light: 0x000000, 0.10, dark: 0xFFFFFF, 0.20)
    }
    
    /// 最多展示的习惯任务数目，决定卡片尺寸
    private let maximumItemCount: Int
    
    /// 最大行数，卡片高度按该数目均分
    private var maximumRowCount: Int {
        let columns = max(columnCount, 1)
        return max(Int(ceil(Double(maximumItemCount) / Double(columns))), 1)
    }
    
    // MARK: - 初始化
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
        return WSHabitTaskRowView()
    }
    
    override func didAddRowView(_ rowView: WSRowView, at index: Int) {
        guard let rowView = rowView as? WSHabitTaskRowView else {
            return
        }
        
        rowView.normalBackColor = Metrics.backColor
        rowView.highlightedBackColor = Metrics.highlightedBackColor
        rowView.contentCornerRadius = Metrics.cornerRadius
        rowView.contentInsets = Metrics.contentInsets
        rowView.didSelectTaskHandler = { [weak self] dataItem in
            self?.interactor?.performAction(with: dataItem)
        }
    }
    
    // MARK: - 布局
    /// 卡片尺寸按最大行数均分，实际条数不足时剩余区域留空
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
            (rowView as? WSHabitTaskRowView)?.update(with: items[safe: index])
        }
    }
}
