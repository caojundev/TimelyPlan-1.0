//
//  WSFocusUserTimerGridContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/25.
//

import Foundation
import UIKit

// MARK: - 网格内容视图

/// 用户计时器网格内容视图，各尺寸共用。
///
/// 按列数等分排列行视图，行高按最多展示的数目均分；实际条数不足时
/// 不再展示空白卡片，剩余区域留空，点击空白区域可打开配置界面。
class WSFocusUserTimerGridContentView: WSRowListView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 12.0)
        
        /// 卡片间距
        static let spacing: CGFloat = 8.0
    }
    
    /// 最多展示的计时器数目，决定卡片尺寸
    private let maximumItemCount: Int
    
    /// 最大行数，卡片高度按该数目均分
    private var maximumRowCount: Int {
        let columns = max(columnCount, 1)
        return max(Int(ceil(Double(maximumItemCount) / Double(columns))), 1)
    }
    
    // MARK: - 初始化
    /// 初始化内容视图
    /// - Parameters:
    ///   - itemCount: 卡片数量，与交互器最多展示的计时器数目保持一致
    ///   - columnCount: 每行卡片数
    init(itemCount: Int, columnCount: Int) {
        self.maximumItemCount = max(itemCount, 0)
        super.init(frame: .zero)
        
        /// 列数不超过条数，避免出现空列
        let columns = min(max(columnCount, 1), max(itemCount, 1))
        self.padding = Metrics.padding
        self.columnCount = columns
        self.rowCount = 0
        self.rowSpacing = Metrics.spacing
        self.columnSpacing = Metrics.spacing
        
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
        let items = (dataItem as? WSFocusUserTimersDataItem)?.items ?? []
        let columns = max(columnCount, 1)
        rowCount = items.isEmpty ? 0 : Int(ceil(Double(items.count) / Double(columns)))
        super.update(with: dataItem)
        
        for (index, rowView) in rowViews.enumerated() {
            /// 最后一行可能多出空位，隐藏空位避免出现空白卡片
            rowView.isHidden = index >= items.count
            (rowView as? WSFocusUserTimerRowView)?.update(with: items[safe: index])
        }
    }
}
