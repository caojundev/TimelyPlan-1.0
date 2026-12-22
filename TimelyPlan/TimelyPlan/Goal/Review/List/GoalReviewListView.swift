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
class GoalReviewListView: TPGroupTableView {
    struct Config {
        /// 区块头高度
        static let headerHeight: CGFloat = 44.0
        /// 区块头内间距
        static let headerPadding = UIEdgeInsets(top: 10.0, left: 16.0, bottom: 0.0, right: 16.0)
        /// 单元格高度
        static let rowHeight: CGFloat = 60.0
    }
    
    /// 选中复盘回调
    var didSelectReview: ((GoalReview) -> Void)?

    /// 列表内容边距
    var contentInset: UIEdgeInsets {
        get {
            return tableView.contentInset
        }

        set {
            tableView.contentInset = newValue
        }
    }
    
    /// 列表 ViewModel
    private let viewModel: GoalReviewViewModel
    
    // MARK: - Initialization
    
    init(goalPlan: GoalPlan? = nil,
         frame: CGRect = .zero,
         style: UITableView.Style = .insetGrouped) {
        self.viewModel = GoalReviewViewModel(goalPlan: goalPlan)
        super.init(frame: frame, style: style)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setup() {
        adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        placeholderProvider = viewModel.placeholderProvider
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
    
    // MARK: - Public Methods
    
    /// 更新所属目标计划
    func updateGoalPlan(_ goalPlan: GoalPlan?) {
        viewModel.updateGoalPlan(goalPlan)
    }
    
    // MARK: - Data
    
    /// 处理复盘数据变更
    private func handleGoalReviewsChanged(_ change: GoalReviewListChange?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                return
            }
            
            self.groups = self.viewModel.dayGroups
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
    private func configureHeaderView(_ headerView: UITableViewHeaderFooterView, in section: Int) {
        guard let headerView = headerView as? TPDefaultInfoTableHeaderFooterView,
              let group = sectionObject(at: section) as? GoalReviewDayGroup else {
            return
        }
        
        headerView.contentPadding = Config.headerPadding
        headerView.titleConfig.font = .boldSystemFont(ofSize: 13.0)
        headerView.titleConfig.textColor = resGetColor(.title)
        headerView.title = dateTitle(for: group.day)
    }
    
    // MARK: - TPTableViewAdapterDelegate
    
    override func adapter(_ adapter: TPTableViewAdapter, classForCellAt indexPath: IndexPath) -> AnyClass? {
        return GoalReviewListCell.self
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return Config.rowHeight
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, didDequeCell cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        guard let cell = cell as? GoalReviewListCell else {
            return
        }
        
        cell.review = adapter.item(at: indexPath) as? GoalReview
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, didSelectRowAt indexPath: IndexPath) {
        guard let review = adapter.item(at: indexPath) as? GoalReview else {
            return
        }
        
        TPImpactFeedback.impactWithSoftStyle()
        didSelectReview?(review)
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, classForHeaderInSection section: Int) -> AnyClass? {
        guard adapter.object(at: section) is GoalReviewDayGroup else {
            return UITableViewHeaderFooterView.self
        }
        
        return TPDefaultInfoTableHeaderFooterView.self
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, heightForHeaderInSection section: Int) -> CGFloat {
        guard adapter.object(at: section) is GoalReviewDayGroup else {
            return 0.0
        }
        
        return Config.headerHeight
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, didDequeHeader headerView: UITableViewHeaderFooterView, inSection section: Int) {
        configureHeaderView(headerView, in: section)
    }
    
    override func adapter(_ adapter: TPTableViewAdapter, updateHeaderInSection section: Int) {
        guard let headerView = adapter.headerView(in: section) else {
            return
        }
        
        configureHeaderView(headerView, in: section)
    }
}
