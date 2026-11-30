//
//  WSCountdownEventsContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/22.
//

import Foundation
import UIKit

// MARK: - 展示条数

/// 倒数日「事项」类组件的展示条数。
///
/// 各组件唯一的差异是展示条数：小号 2 条、中号列表 3 条、中号网格 4 条、中号三列 3 条、
/// 大号列表 5 条、大号网格 8 条。交互器取数与内容视图行数共用这里的常量，避免两处分别硬编码。
enum WSCountdownEventsItemCount {
    
    /// 小号组件的展示条数
    static let small = 2
    
    /// 中号·列表组件的展示条数
    static let mediumList = 3
    
    /// 中号·网格组件的展示条数
    static let mediumGrid = 4
    
    /// 中号·三列组件的展示条数
    static let mediumColumns = 3
    
    /// 大号·列表组件的展示条数
    static let largeList = 5
    
    /// 大号·网格组件的展示条数
    static let largeGrid = 8
}

// MARK: - 内容视图

/// 倒数日「事项」内容视图。
///
/// 把若干行视图按列数等分排列：列表为单列逐行（无内边距、无间隔），
/// 卡片网格为多列（带内边距与间隔，并给行视图应用卡片风格）。
/// 行视图的类型、显示条数与排列方式由初始化参数决定，各尺寸组件共用同一套排列算法；
/// 行高按最多展示条数均分，实际条数不足时不创建空白行。
class WSCountdownEventsContentView: WSRowListView {
    
    /// 卡片风格。为 nil 表示纯列表，不给行视图加底色
    private let cardStyle: WSCountdownEventsCardStyle?
    
    /// 行视图的构建闭包
    private let rowViewBuilder: () -> WSCountdownEventRowBaseView
    
    /// 最多展示的事项数目，决定行高
    private let maximumItemCount: Int
    
    /// 最大行数，行高按该数目均分
    private var maximumRowCount: Int {
        let columns = max(columnCount, 1)
        return max(Int(ceil(Double(maximumItemCount) / Double(columns))), 1)
    }
    
    /// 初始化内容视图
    /// - Parameters:
    ///   - itemCount: 最多展示的事项数目，与交互器保持一致，决定行高
    ///   - columnCount: 每行个数
    ///   - contentInsets: 内容与组件边缘的间距
    ///   - spacing: 行视图之间的间距，行列一致
    ///   - cardStyle: 卡片风格，为 nil 时按纯列表排列
    ///   - makeRowView: 行视图的构建闭包
    init(itemCount: Int,
         columnCount: Int = 1,
         contentInsets: UIEdgeInsets = .zero,
         spacing: CGFloat = 0.0,
         cardStyle: WSCountdownEventsCardStyle? = nil,
         makeRowView: @escaping () -> WSCountdownEventRowBaseView = { WSCountdownEventRowView() }) {
        self.cardStyle = cardStyle
        self.rowViewBuilder = makeRowView
        self.maximumItemCount = max(itemCount, 0)
        super.init(frame: .zero)
        
        /// 列数不超过条数，避免出现空列
        let columns = min(max(columnCount, 1), max(itemCount, 1))
        self.padding = contentInsets
        self.columnCount = columns
        self.rowCount = 0
        self.rowSpacing = spacing
        self.columnSpacing = spacing
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 行视图
    override func makeRowView(at index: Int) -> WSRowView {
        return rowViewBuilder()
    }
    
    override func didAddRowView(_ rowView: WSRowView, at index: Int) {
        guard let rowView = rowView as? WSCountdownEventRowBaseView else {
            return
        }
        
        applyCardStyle(to: rowView)
        
        /// 行内点击直接交给交互器处理
        rowView.didSelectItemHandler = { [weak self] dataItem in
            self?.interactor?.performAction(with: dataItem)
        }
    }
    
    /// 给行视图应用卡片风格
    private func applyCardStyle(to rowView: WSCountdownEventRowBaseView) {
        guard let cardStyle = cardStyle else {
            return
        }
        
        rowView.normalBackColor = cardStyle.backColor
        rowView.highlightedBackColor = cardStyle.highlightedBackColor
        rowView.contentCornerRadius = cardStyle.cornerRadius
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
        let dataItems = (dataItem as? WSCountdownEventsDataItem)?.items ?? []
        let columns = max(columnCount, 1)
        rowCount = dataItems.isEmpty ? 0 : Int(ceil(Double(dataItems.count) / Double(columns)))
        super.update(with: dataItem)
        
        for (index, rowView) in rowViews.enumerated() {
            /// 最后一行可能多出空位，隐藏空位避免出现空白行
            rowView.isHidden = index >= dataItems.count
            (rowView as? WSCountdownEventRowBaseView)?.update(with: dataItems[safe: index])
        }
    }
}
