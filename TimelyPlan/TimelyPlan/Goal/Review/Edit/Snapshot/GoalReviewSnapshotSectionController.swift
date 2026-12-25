//
//  GoalReviewSnapshotSectionController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/21.
//

import Foundation
import UIKit

/// 复盘快照区块控制器
class GoalReviewSnapshotSectionController: TPTableItemSectionController {

    struct Config {
        /// 区块标题内间距
        static let headerPadding = UIEdgeInsets(top: 15.0,
                                                left: 0.0,
                                                bottom: 0.0,
                                                right: 16.0)
        /// 区块标题高度
        static let headerHeight: CGFloat = 50.0
        /// Footer 高度
        static let footerHeight: CGFloat = 44.0
        /// 默认最大显示数量
        static let defaultMaxVisibleCount = 3
    }

    /// 快照数组
    var snapshots: [GoalReview.Snapshot] = [] {
        didSet {
            guard oldValue != snapshots else {
                return
            }

            rebuildCellItems()
            updateHeaderItem()
            reloadSectionIfNeeded()
        }
    }

    /// 最大显示快照数目，`nil` 表示不限制
    var maxVisibleCount: Int? = Config.defaultMaxVisibleCount {
        didSet {
            guard oldValue != maxVisibleCount else {
                return
            }

            reloadSectionIfNeeded()
        }
    }

    /// 是否显示区块头信息，初始化时确定
    let showsHeader: Bool

    /// 是否已展开
    private(set) var isExpanded: Bool = false

    /// 全部快照条目
    private var allCellItems: [GoalReviewSnapshotTableCellItem] = []

    /// 无快照占位单元格
    lazy var noSnapshotCellItem: TFPlaceholderTableCellItem = {
        let cellItem = TFPlaceholderTableCellItem()
        cellItem.height = 80.0
        cellItem.placeholderTitle = resGetString("No Snapshots")
        return cellItem
    }()
    
    override var cellItems: [TPBaseTableCellItem]? {
        get {
            guard visibleItemCount > 0 else {
                return [noSnapshotCellItem]
            }
            
            return visibleCellItems()
        }

        set {}
    }

    // MARK: - Initialization

    /// 初始化快照区块控制器
    /// - Parameter showsHeader: 是否显示区块头信息，默认显示
    init(showsHeader: Bool = true) {
        self.showsHeader = showsHeader
        super.init()
        headerItem.title = resGetString("Snapshots")
        headerItem.height = Config.headerHeight
        headerItem.padding = Config.headerPadding
        updateHeaderItem()
        footerItem.height = 0.0
    }

    // MARK: - 条目

    /// 更新区块标题信息
    private func updateHeaderItem() {
        guard !snapshots.isEmpty else {
            headerItem.valueConfig = .valueText(nil)
            return
        }

        headerItem.valueConfig = .valueText("\(snapshots.count)")
    }

    /// 当前显示的条目
    private func visibleCellItems() -> [GoalReviewSnapshotTableCellItem] {
        let count = visibleItemCount
        guard count < allCellItems.count else {
            return allCellItems
        }

        return Array(allCellItems[0..<count])
    }

    /// 当前显示的条目数量
    private var visibleItemCount: Int {
        if isExpanded {
            return snapshots.count
        }

        guard let maxVisibleCount = maxVisibleCount else {
            return snapshots.count
        }

        return min(snapshots.count, max(0, maxVisibleCount))
    }

    /// 被隐藏的条目数量
    private var hiddenItemCount: Int {
        return max(0, snapshots.count - visibleItemCount)
    }

    /// 是否需要显示展开/收起 Footer
    private var shouldShowFooter: Bool {
        guard let maxVisibleCount = maxVisibleCount else {
            return false
        }

        return snapshots.count > max(0, maxVisibleCount)
    }

    /// 重新构建全部快照条目
    private func rebuildCellItems() {
        allCellItems = snapshots.map { GoalReviewSnapshotTableCellItem(snapshot: $0) }
    }

    /// 刷新区块
    private func reloadSectionIfNeeded() {
        adapter?.performSectionUpdate(forSectionObject: self, rowAnimation: .fade)
    }

    /// 切换展开状态
    private func toggleExpansion() {
        isExpanded.toggle()
        reloadSectionIfNeeded()
    }

    // MARK: - Header

    override func heightForHeader() -> CGFloat {
        return showsHeader ? headerItem.height : 0.0
    }

    override func classForHeader() -> AnyClass? {
        return showsHeader ? headerItem.registerClass : nil
    }

    override func didDequeHeader(_ headerView: UITableViewHeaderFooterView) {
        guard showsHeader else {
            return
        }

        super.didDequeHeader(headerView)
    }

    // MARK: - Footer

    override func heightForFooter() -> CGFloat {
        return shouldShowFooter ? Config.footerHeight : 0.0
    }

    override func classForFooter() -> AnyClass? {
        return shouldShowFooter ? GoalReviewSnapshotFooterView.self : nil
    }

    override func didDequeFooter(_ footerView: UITableViewHeaderFooterView) {
        guard let footerView = footerView as? GoalReviewSnapshotFooterView else {
            return
        }

        footerView.configure(hiddenCount: hiddenItemCount, isExpanded: isExpanded)
        footerView.onToggleTapped = { [weak self] in
            self?.toggleExpansion()
        }
    }
}

// MARK: - Footer 视图

/// 复盘快照展开/收起 Footer 视图
final class GoalReviewSnapshotFooterView: UITableViewHeaderFooterView {

    var onToggleTapped: (() -> Void)?

    private let toggleButton: TPDefaultButton = {
        let button = TPDefaultButton()
        button.titleConfig.font = .boldSystemFont(ofSize: 12.0)
        button.titleConfig.textColor = .primary
        button.imageConfig.color = .primary
        button.imageConfig.size = .size(3)
        button.imageConfig.shouldRenderImageWithColor = true

        button.preferredTappedScale = 0.9
        button.scaleMaxLength = 5.0
        button.imageConfig.margins = UIEdgeInsets(right: 2.0)
        button.padding = UIEdgeInsets(top: 8.0, left: 8.0, bottom: 8.0, right: 20.0)
        return button
    }()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        let backgroundView = UIView()
        backgroundView.backgroundColor = .clear
        self.backgroundView = backgroundView
        contentView.addSubview(toggleButton)
        toggleButton.addTarget(self, action: #selector(toggleButtonTapped), for: .touchUpInside)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        toggleButton.sizeToFit()
        toggleButton.alignCenter()
    }

    func configure(hiddenCount: Int, isExpanded: Bool) {
        if isExpanded {
            toggleButton.title = resGetString("Collapse")
            toggleButton.image = resGetImage("triangle_up_12")
        } else {
            let format = resGetString("%ld more snapshots")
            toggleButton.title = String(format: format, hiddenCount)
            toggleButton.image = resGetImage("triangle_down_12")
        }

        setNeedsLayout()
    }

    @objc private func toggleButtonTapped() {
        onToggleTapped?()
    }
}
