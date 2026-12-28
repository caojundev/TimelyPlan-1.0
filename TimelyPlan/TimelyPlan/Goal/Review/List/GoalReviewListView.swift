//
//  GoalReviewListView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/18.
//

import Foundation
import UIKit

/// 目标复盘列表视图
///
/// 按复盘日分组展示目标复盘，区块头视图显示日期，数据由 `GoalReviewViewModel` 提供。
class GoalReviewListView: TPGroupCollectionView {
    
    struct Config {
        /// 区块头高度
        static let headerHeight: CGFloat = 44.0
        /// 区块头内间距
        static let headerPadding = UIEdgeInsets(top: 10.0, left: 16.0, bottom: 0.0, right: 16.0)
        /// 行间距
        static let lineSpacing: CGFloat = 8.0
        /// 区块边距
        static let sectionMargins = UIEdgeInsets(top: 4.0, left: 15.0, bottom: 12.0, right: 15.0)
    }
    
    /// 选中复盘回调
    var didSelectReview: ((GoalReview) -> Void)?

    /// 布局管理器
    private let layoutManager = GoalReviewCardLayoutManager()

    /// 菜单处理器
    private let menuProcessor = GoalReviewMenuProcessor()

    /// 上次布局宽度
    private var layoutWidth: CGFloat = 0.0
    
    /// 列表 ViewModel
    private let viewModel: GoalReviewViewModel
    
    // MARK: - Initialization
    
    init(goalPlan: GoalPlan? = nil, frame: CGRect = .zero) {
        self.viewModel = GoalReviewViewModel(goalPlan: goalPlan)
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setup() {
        sectionLayout.edgeMargins = Config.sectionMargins
        sectionLayout.lineSpacing = Config.lineSpacing
        adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        adapter.cellStyle.borderWidth = 1.0
        adapter.cellStyle.borderColor = GoalReviewCardColors.separator
        adapter.cellStyle.selectedBorderColor = GoalReviewCardColors.selectedSeparator
        
        placeholderProvider = viewModel.placeholderProvider
        shouldShowPlaceholder = { [weak self] in
            return self?.showPlaceholder() ?? true
        }
        addRefreshControl()
        
        refreshHandler = { [weak self] in
            guard let self = self else {
                return
            }
            
            self.viewModel.setNeedsRefresh()
            self.viewModel.loadGoalReviews()
        }
        
        viewModel.goalReviewsDidChange = { [weak self] change in
            self?.handleGoalReviewsChanged(change)
        }
        
        viewModel.loadGoalReviews()
    }
    
    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        let width = bounds.width - Config.sectionMargins.horizontalLength
        guard width > 0.0, abs(layoutWidth - width) > 0.5 else {
            return
        }
        
        layoutWidth = width
        layoutManager.width = width
        /// 保留已有布局对象引用，使可见单元格持有的 layout 随宽度变化重新计算
        collectionViewLayout.invalidateLayout()
    }
    
    // MARK: - Public Methods
    
    /// 更新所属目标计划
    func updateGoalPlan(_ goalPlan: GoalPlan?) {
        viewModel.updateGoalPlan(goalPlan)
    }
    
    /// 是否显示占位视图
    private func showPlaceholder() -> Bool {
        guard let groups = self.groups else {
            return true
        }
        
        return groups.count == 0
    }
    
    // MARK: - Data
    
    /// 处理复盘数据变更
    private func handleGoalReviewsChanged(_ change: GoalReviewListChange?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                return
            }
            
            self.groups = self.viewModel.dayGroups
            self.layoutManager.removeAllLayouts()
            self.performUpdate()
        }
    }
    
    // MARK: - Header
    
    /// 区块头视图日期文本
    private func dateTitle(for day: DayIntegerKey) -> String {
        guard let date = Date.dateFromDayIntegerKey(day) else {
            return ""
        }
        
        return date.monthDayWeekdaySymbolString
    }
    
    /// 配置区块头视图
    private func configureHeaderView(_ headerView: UICollectionReusableView, in section: Int) {
        guard let headerView = headerView as? TPCollectionHeaderFooterView,
              let group = sectionObject(at: section) as? GoalReviewDayGroup else {
            return
        }
        
        headerView.contentPadding = Config.headerPadding
        headerView.titleConfig.font = .boldSystemFont(ofSize: 15.0)
        headerView.titleConfig.textColor = resGetColor(.title)
        headerView.title = dateTitle(for: group.day)
    }
    
    // MARK: - TPCollectionViewAdapterDelegate
    
    override func adapter(_ adapter: TPCollectionViewAdapter, classForCellAt indexPath: IndexPath) -> AnyClass? {
        return GoalReviewListCell.self
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, didDequeCell cell: UICollectionViewCell, at indexPath: IndexPath) {
        guard let cell = cell as? GoalReviewListCell,
              let review = adapter.item(at: indexPath) as? GoalReview else {
            return
        }
        
        cell.layout = layout(for: review)
        cell.cardView.didClickMore = { [weak self, weak cell] review in
            guard let self = self, let cell = cell else {
                return
            }

            self.showMenu(for: review, sourceView: cell.cardView.moreButton)
        }
        cell.cardView.didClickViewAllSnapshots = { review in
            GoalPresenter.showGoalReviewSnapshots(review)
        }
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard let review = adapter.item(at: indexPath) as? GoalReview else {
            return .zero
        }
        
        return layout(for: review).size
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, didSelectItemAt indexPath: IndexPath) {
        guard let review = adapter.item(at: indexPath) as? GoalReview else {
            return
        }
        
        TPImpactFeedback.impactWithSoftStyle()
        didSelectReview?(review)
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, classForHeaderInSection section: Int) -> AnyClass? {
        guard adapter.object(at: section) is GoalReviewDayGroup else {
            return UICollectionReusableView.self
        }
        
        return TPCollectionHeaderFooterView.self
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, sizeForHeaderInSection section: Int) -> CGSize {
        guard adapter.object(at: section) is GoalReviewDayGroup else {
            return .zero
        }
        
        let collectionSize = adapter.collectionViewSize()
        return CGSize(width: collectionSize.width, height: Config.headerHeight)
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, didDequeHeader headerView: UICollectionReusableView, inSection section: Int) {
        super.adapter(adapter, didDequeHeader: headerView, inSection: section)
        configureHeaderView(headerView, in: section)
    }
    
    override func adapter(_ adapter: TPCollectionViewAdapter, updateHeaderInSection section: Int) {
        super.adapter(adapter, updateHeaderInSection: section)
        if let headerView = adapter.headerView(in: section) {
            configureHeaderView(headerView, in: section)
        }
    }
    
    // MARK: - Helpers

    /// 获取目标复盘对应的卡片布局
    private func layout(for review: GoalReview) -> GoalReviewCardInfoLayout {
        let collectionSize = adapter.collectionViewSize()
        layoutManager.width = collectionSize.width - Config.sectionMargins.horizontalLength
        return layoutManager.layout(for: review)
    }

    /// 显示目标复盘操作菜单
    private func showMenu(for review: GoalReview, sourceView: UIView) {
        let menuController = GoalReviewMenuController(goalReview: review)
        menuController.didSelectMenuActionType = { [weak self] type in
            self?.menuProcessor.performMenuAction(type, for: review)
        }

        menuController.showMenu(from: sourceView)
    }
}
