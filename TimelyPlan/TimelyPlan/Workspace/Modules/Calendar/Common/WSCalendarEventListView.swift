//
//  WSCalendarEventListView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/11/7.
//

import Foundation
import UIKit

/// 日历组件通用的事项列表视图。
///
/// 按天分 section：每个 section 一个日期头视图，其下排布当天的事项行；
/// 按天依次完整展示，某天放不下时才在该天最后一行之后（空间不足时让出该行）用
/// 「更多 x 个」提示这一天剩余的事项，已完整展示的日期不受后面还有日期的影响。
/// 子类只需提供分组数、行数、视图工厂与数据绑定；数据变化后调用 `reloadData()`
/// （覆写 `update(with:)` 时调用 `super` 即可）。
/// 布局结果按 `layoutFrame()` 缓存，只有布局区域变化或 `reloadData()` 才重新排布。
class WSCalendarEventListView: WSPluginContentView {

    // MARK: - 布局结果
    private struct HeaderLayout {
        let section: Int
        let frame: CGRect
    }

    private struct RowLayout {
        let indexPath: IndexPath
        let frame: CGRect
    }

    private struct Layout {
        let frame: CGRect
        var headers: [HeaderLayout] = []
        var rows: [RowLayout] = []
        var moreSection: Int?
        var moreCount: Int = 0
        var moreFrame: CGRect?

        var isEmpty: Bool {
            return headers.isEmpty && rows.isEmpty && moreSection == nil
        }
    }

    // MARK: - 尺寸配置
    /// 日期头视图高度，设为 0 时不展示头视图
    var sectionHeaderHeight: CGFloat = 18.0 { didSet { reloadData() } }

    /// 头视图与首行的间距
    var headerRowSpacing: CGFloat = 4.0 { didSet { reloadData() } }

    /// 事项行高度
    var rowHeight: CGFloat = 36.0 { didSet { reloadData() } }

    /// 事项行间距
    var rowSpacing: CGFloat = 0.0 { didSet { reloadData() } }

    /// 相邻两天的间距
    var sectionSpacing: CGFloat = 4.0 { didSet { reloadData() } }

    /// 「更多」入口的最小高度。下方剩余空间更大时入口会撑满到列表底部（最多一个行位），文字在其中垂直居中
    var moreEntryHeight: CGFloat = 18.0 { didSet { reloadData() } }

    /// 「更多」入口的左缩进
    var moreLeadingInset: CGFloat = 8.0 { didSet { reloadData() } }

    // MARK: - 子类数据
    /// 天数
    var numberOfSections: Int { return 0 }

    /// 指定天的事项数
    func numberOfRows(in section: Int) -> Int { return 0 }

    /// 头视图文案。默认头视图用该文案展示日期
    func headerTitle(at section: Int) -> String? { return nil }

    /// 头视图对应的日期。默认头视图点击时据此打开这一天的事项列表，为空时不响应点击
    func headerDate(at section: Int) -> Date? { return nil }

    // MARK: - 子类视图
    /// 创建头视图，只在 section 首次可见时调用一次。默认使用 `WSCalendarEventHeaderView`，
    /// 点击时打开该天的事项列表
    func makeHeaderView(at section: Int) -> UIView {
        let headerView = WSCalendarEventHeaderView()
        headerView.didSelectHandler = { [weak self] date in
            (self?.interactor as? WSCalendarEventContentInteractor)?.openEventList(on: date)
        }
        return headerView
    }

    /// 头视图加入层级后调用，用于一次性配置外观
    func didAddHeaderView(_ headerView: UIView, at section: Int) {}

    /// 绑定头视图数据，自定义头视图时一并覆写
    func updateHeaderView(_ headerView: UIView, at section: Int) {
        guard let headerView = headerView as? WSCalendarEventHeaderView else {
            return
        }

        headerView.title = headerTitle(at: section)
        headerView.date = headerDate(at: section)
    }

    /// 创建事项行，只在索引首次可见时调用一次。默认使用 `WSCalendarEventRowView`
    func makeRowView(at indexPath: IndexPath) -> WSRowView {
        return WSCalendarEventRowView()
    }

    /// 事项行加入层级后调用，用于一次性配置外观与交互
    func didAddRowView(_ rowView: WSRowView, at indexPath: IndexPath) {}

    /// 绑定事项行数据
    func updateRowView(_ rowView: WSRowView, at indexPath: IndexPath) {}

    /// 「更多」入口展示的数量。默认只统计未展示完的那个 section 剩余的事项
    func moreItemCount(in section: Int, hiddenRowCount: Int) -> Int {
        return hiddenRowCount
    }

    /// 空白视图，无事项时展示
    func makeEmptyView() -> WSPluginEmptyPlaceholderView {
        return WSPluginDefaultEmptyPlaceholderView()
    }

    // MARK: - 交互
    /// 点击「更多」入口，参数为被截断的 section
    var didSelectMoreHandler: ((Int) -> Void)?

    // MARK: - 状态
    private var headerViews: [Int: UIView] = [:]
    private var rowViews: [IndexPath: WSRowView] = [:]
    private var emptyView: WSPluginEmptyPlaceholderView?
    private var layout: Layout?
    private var needsBind = true

    private lazy var moreLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 11.0)
        label.textColor = .secondaryLabel
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        label.isUserInteractionEnabled = true
        label.isHidden = true
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(moreLabel)
        moreLabel.addGestureRecognizer(UITapGestureRecognizer(target: self,
                                                              action: #selector(didTapMore)))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 刷新
    /// 数据或配置变化后调用，重新计算布局并绑定数据
    func reloadData() {
        layout = nil
        needsBind = true
        setNeedsLayout()
    }

    override func update(with dataItem: WSPluginDataItem?) {
        super.update(with: dataItem)
        reloadData()
    }

    /// 没有任何事项时展示空白视图
    var isShowingEmptyView: Bool {
        return contentSections().isEmpty
    }

    /// 全部内容完整展示所需的高度，父视图可据此计算列表高度
    var contentHeight: CGFloat {
        let sections = contentSections()
        guard !sections.isEmpty else {
            return 0.0
        }

        var height = sections.reduce(0.0) { $0 + sectionHeight(forRows: $1.rows) }
        height += CGFloat(sections.count - 1) * max(sectionSpacing, 0.0)
        return height + padding.top + padding.bottom
    }

    // MARK: - 布局
    override func layoutSubviews() {
        super.layoutSubviews()
        applyLayoutIfNeeded()
    }

    /// 布局区域未变化且未 reloadData 时直接复用上次的布局结果
    private func applyLayoutIfNeeded() {
        let frame = layoutFrame()
        guard frame.width > 0.0, frame.height > 0.0 else {
            return
        }

        if let layout = layout, layout.frame == frame {
            return
        }

        let newLayout = makeLayout(in: frame)
        layout = newLayout

        let shouldBind = needsBind
        needsBind = false
        apply(newLayout, bind: shouldBind)
    }

    private func contentSections() -> [(section: Int, rows: Int)] {
        var sections: [(section: Int, rows: Int)] = []
        for section in 0..<max(numberOfSections, 0) {
            let rows = max(numberOfRows(in: section), 0)
            guard rows > 0 else {
                continue
            }

            sections.append((section, rows))
        }

        return sections
    }

    private func sectionHeight(forRows rows: Int) -> CGFloat {
        let header = max(sectionHeaderHeight, 0.0)
        let headerSpacing = header > 0.0 ? max(headerRowSpacing, 0.0) : 0.0
        let row = max(rowHeight, 0.0)
        return header + headerSpacing + CGFloat(rows) * row + CGFloat(rows - 1) * max(rowSpacing, 0.0)
    }

    /// 按可用高度自上而下依次排布各天。只有某天放不下时才为「更多」入口腾位置：
    /// 已完整展示的日期不会被后面还有的日期挤掉最后一行，因此不会凭空出现「更多」。
    private func makeLayout(in frame: CGRect) -> Layout {
        var result = Layout(frame: frame)
        let sections = contentSections()
        guard !sections.isEmpty else {
            return result
        }

        let epsilon: CGFloat = 0.001
        let headerSize = max(sectionHeaderHeight, 0.0)
        let firstRowSpacing = headerSize > 0.0 ? max(headerRowSpacing, 0.0) : 0.0
        let rowSize = max(rowHeight, 0.0)
        let rowSpacing = max(self.rowSpacing, 0.0)
        let moreMinHeight = min(max(moreEntryHeight, 0.0), frame.height)

        var y = frame.minY
        for (index, item) in sections.enumerated() {
            if index > 0 {
                y += max(sectionSpacing, 0.0)
            }

            /// 日期头放不下时直接结束：不再展示后面的日期，也不出现「更多」
            if headerSize > 0.0 {
                guard y + headerSize <= frame.maxY + epsilon else {
                    /// 什么都放不下时至少要给出「更多」入口，避免只显示空白提示
                    if result.isEmpty, frame.maxY - y >= moreMinHeight - epsilon {
                        _ = placeMore(&result, section: item.section, hiddenRowCount: item.rows,
                                      frame: frame, top: y,
                                      minHeight: moreMinHeight, maximumHeight: rowSize)
                    }

                    return result
                }

                result.headers.append(HeaderLayout(section: item.section,
                                                   frame: CGRect(x: frame.minX,
                                                                 y: y,
                                                                 width: frame.width,
                                                                 height: headerSize)))
                y += headerSize
            }

            var visibleRows: [RowLayout] = []
            while visibleRows.count < item.rows {
                let top = y + (visibleRows.isEmpty ? firstRowSpacing : rowSpacing)
                guard top + rowSize <= frame.maxY + epsilon else {
                    break
                }

                visibleRows.append(RowLayout(indexPath: IndexPath(row: visibleRows.count, section: item.section),
                                             frame: CGRect(x: frame.minX, y: top,
                                                           width: frame.width, height: rowSize)))
                y = top + rowSize
            }

            /// 当天事项全部放得下，继续排下一天
            if visibleRows.count >= item.rows {
                result.rows.append(contentsOf: visibleRows)
                continue
            }

            /// 当天放不下：入口紧接在最后一行（或首行位置）之后并占满其下方的剩余空间，
            /// 空间不足最小高度时让出当天最后一行给入口占位
            let showsMore = moreMinHeight > 0.0
                && moreItemCount(in: item.section, hiddenRowCount: item.rows - visibleRows.count) > 0
            var moreTop = visibleRows.isEmpty ? y + firstRowSpacing : y + rowSpacing
            if showsMore {
                while frame.maxY - moreTop < moreMinHeight - epsilon, !visibleRows.isEmpty {
                    moreTop = visibleRows.removeLast().frame.minY
                }
            }

            let morePlaced = showsMore && placeMore(&result,
                                                    section: item.section,
                                                    hiddenRowCount: item.rows - visibleRows.count,
                                                    frame: frame,
                                                    top: moreTop,
                                                    minHeight: moreMinHeight,
                                                    maximumHeight: rowSize)
            result.rows.append(contentsOf: visibleRows)

            /// 入口都放不下时不留只有日期头的空 section
            if !morePlaced, visibleRows.isEmpty {
                result.headers.removeAll { $0.section == item.section }
            }

            return result
        }

        return result
    }

    /// 记录「更多」入口：高度占满 `top` 以下的剩余空间（最多一个行位），
    /// 文字在其中垂直居中，既不贴着最后一行，也不会在底部留出大片空白。
    /// 放不下或被关闭时返回 false，由调用方决定是否保留当天内容
    private func placeMore(_ layout: inout Layout, section: Int, hiddenRowCount: Int,
                           frame: CGRect, top: CGFloat,
                           minHeight: CGFloat, maximumHeight: CGFloat) -> Bool {
        let count = moreItemCount(in: section, hiddenRowCount: hiddenRowCount)
        let available = frame.maxY - top
        guard count > 0, available >= minHeight - 0.001 else {
            return false
        }

        /// 剩余空间比一个行位更高时封顶到行位，多出来的空间上下均分
        let height = min(available, max(maximumHeight, minHeight))
        let originY = top + (available - height) / 2.0

        layout.moreSection = section
        layout.moreCount = count
        let leading = min(max(moreLeadingInset, 0.0), frame.width)
        layout.moreFrame = CGRect(x: frame.minX + leading,
                                  y: originY,
                                  width: max(frame.width - leading, 0.0),
                                  height: height)
        return true
    }

    // MARK: - 视图
    private func apply(_ layout: Layout, bind: Bool) {
        let showsEmpty = layout.isEmpty
        updateEmptyView(showsEmpty: showsEmpty, frame: layout.frame)

        let visibleSections = Set(layout.headers.map { $0.section })
        for (section, view) in headerViews {
            view.isHidden = showsEmpty || !visibleSections.contains(section)
        }
        for item in layout.headers {
            let (view, isNew) = headerView(at: item.section)
            view.isHidden = false
            view.frame = item.frame
            if bind || isNew {
                updateHeaderView(view, at: item.section)
            }
        }

        let visibleIndexPaths = Set(layout.rows.map { $0.indexPath })
        for (indexPath, view) in rowViews {
            view.isHidden = showsEmpty || !visibleIndexPaths.contains(indexPath)
        }
        for item in layout.rows {
            let (view, isNew) = rowView(at: item.indexPath)
            view.isHidden = false
            view.frame = item.frame
            if bind || isNew {
                updateRowView(view, at: item.indexPath)
            }
        }

        moreLabel.isHidden = layout.moreFrame == nil
        if let moreFrame = layout.moreFrame {
            moreLabel.frame = moreFrame
            moreLabel.text = String(format: resGetString("More %ld"), layout.moreCount)
            /// 入口紧跟在事项行之后，需保持在行视图之上才能点击
            bringSubviewToFront(moreLabel)
        }
    }

    private func headerView(at section: Int) -> (UIView, Bool) {
        if let view = headerViews[section] {
            return (view, false)
        }

        let view = makeHeaderView(at: section)
        headerViews[section] = view
        addSubview(view)
        didAddHeaderView(view, at: section)
        return (view, true)
    }

    private func rowView(at indexPath: IndexPath) -> (WSRowView, Bool) {
        if let view = rowViews[indexPath] {
            return (view, false)
        }

        let view = makeRowView(at: indexPath)
        rowViews[indexPath] = view
        addSubview(view)
        didAddRowView(view, at: indexPath)
        return (view, true)
    }

    private func updateEmptyView(showsEmpty: Bool, frame: CGRect) {
        guard showsEmpty else {
            emptyView?.isHidden = true
            return
        }

        if emptyView == nil {
            let view = makeEmptyView()
            emptyView = view
            addSubview(view)
        }

        guard let view = emptyView else {
            return
        }

        view.interactor = interactor
        view.isHidden = false
        view.origin = frame.origin
        view.size = frame.size
        bringSubviewToFront(view)
    }

    // MARK: - 交互
    @objc private func didTapMore() {
        guard let section = layout?.moreSection else {
            return
        }

        didSelectMoreHandler?(section)
    }
}
