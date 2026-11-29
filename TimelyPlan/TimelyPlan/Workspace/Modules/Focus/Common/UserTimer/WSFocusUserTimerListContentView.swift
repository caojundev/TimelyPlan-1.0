//
//  WSFocusUserTimerListContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/25.
//

import Foundation
import UIKit

// MARK: - 列表内容视图

/// 用户计时器列表内容视图，各尺寸共用。
///
/// 单列纵向排列用户计时器行，行高按最多展示的数目均分；实际条数不足时
/// 不再创建空白行，剩余区域留空，点击空白区域可打开配置界面。
class WSFocusUserTimerListContentView: WSRowListView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(horizontal: 4.0, vertical: 8.0)
        
        /// 行间距
        static let rowSpacing: CGFloat = 0.0
    }
    
    /// 最多展示的计时器数目，决定行高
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
        
        /// 点击行以外的空白区域：打开配置界面选择要展示的计时器
        didTapOutsideRowsHandler = { [weak self] in
            self?.interactor?.performEmptyRowAction()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 行视图
    override func makeRowView(at index: Int) -> WSRowView {
        return WSFocusUserTimerRowView()
    }
    
    override func didAddRowView(_ rowView: WSRowView, at index: Int) {
        guard let rowView = rowView as? WSFocusUserTimerRowView else {
            return
        }
        
        /// 列表不展示卡片底色，整行与开始按钮均响应点击
        rowView.normalBackColor = .clear
        rowView.highlightedBackColor = .clear
        rowView.didClickStartHandler = { [weak self] dataItem in
            self?.startFocus(with: dataItem.timerIdentifier)
        }
    }
    
    // MARK: - 交互
    /// 点击行内开始按钮，开启对应的用户计时器
    private func startFocus(with timerIdentifier: String) {
        (interactor as? WSFocusUserTimerContentInteractor)?.startFocus(with: timerIdentifier)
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
        let items = (dataItem as? WSFocusUserTimersDataItem)?.items ?? []
        let columns = max(columnCount, 1)
        rowCount = items.isEmpty ? 0 : Int(ceil(Double(items.count) / Double(columns)))
        super.update(with: dataItem)
        
        for (index, rowView) in rowViews.enumerated() {
            (rowView as? WSFocusUserTimerRowView)?.update(with: items[safe: index])
        }
    }
}
