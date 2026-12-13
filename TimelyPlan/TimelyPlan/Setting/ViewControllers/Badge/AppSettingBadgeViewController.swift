//
//  AppSettingBadgeViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

import Foundation
import UIKit

/// App 角标设置
class AppSettingBadgeViewController: BaseSettingViewController {
    
    /// 进入页面时的角标配置，用于配置界面及保存时判断是否发生变化
    private var originalConfig: AppBadgeConfig
    
    /// 当前角标数目描述
    private var summaryDescription: ASAttributedString?
    
    /// 描述取数令牌，用于丢弃过期结果
    private var summaryGeneration = 0
    
    override init() {
        originalConfig = AppSetting.shared.badgeConfig
        super.init()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 显示 App 角标
    lazy var showsBadgeCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Show App Badge")
        cellItem.valueChanged = { [weak self] _ in
            self?.refreshSummary()
        }
        return cellItem
    }()
    
    lazy var badgeSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [showsBadgeCellItem]
        return sectionController
    }()
    
    // MARK: - 角标数目描述
    lazy var summaryCellItem: TPDescriptionTableCellItem = {
        let cellItem = TPDescriptionTableCellItem()
        cellItem.selectionStyle = .none
        cellItem.minimumHeight = 40.0
        return cellItem
    }()
    
    lazy var summarySectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = 10.0
        sectionController.footerItem.height = 0.0
        return sectionController
    }()
    
    // MARK: - 今日待办任务
    lazy var todayTodoCellItem: TPSwitchTableCellItem = { [weak self] in
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Today's Tasks")
        cellItem.valueChanged = { [weak self] _ in
            /// 开关状态变化后刷新区块（显示/隐藏“包含已逾期任务”）
            self?.updateTodayTodoSection()
            self?.refreshSummary()
        }
        
        return cellItem
    }()
    
    /// 包含已逾期任务
    lazy var overdueCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Include Overdue Tasks")
        cellItem.valueChanged = { [weak self] _ in
            self?.refreshSummary()
        }
        return cellItem
    }()
    
    lazy var todayTodoSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        return sectionController
    }()
    
    // MARK: - 今日未完成习惯
    lazy var unfinishedHabitsCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Unfinished Habits Today")
        cellItem.valueChanged = { [weak self] _ in
            self?.refreshSummary()
        }
        return cellItem
    }()
    
    lazy var unfinishedHabitsSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [unfinishedHabitsCellItem]
        return sectionController
    }()
    
    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("App Badge")
        setupActionsBar(actions: [saveAction])
        loadConfig()
        setupSectionControllers()
        reloadData()
        
        /// 数目取数完成后才展示描述区块
        refreshSummary()
    }
    
    override func clickSave() {
        let config = makeBadgeConfig()
        /// 角标配置改变时才保存，保存后由 AppBadgeManager 监听配置变化自动刷新角标
        if config != originalConfig {
            AppSetting.shared.badgeConfig = config
        }
        
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - 配置
    /// 将进入页面时的角标配置应用到界面
    private func loadConfig() {
        showsBadgeCellItem.isOn = originalConfig.showsBadge
        todayTodoCellItem.isOn = originalConfig.showsTodayTodo
        overdueCellItem.isOn = originalConfig.includesOverdueTasks
        unfinishedHabitsCellItem.isOn = originalConfig.showsUncompletedHabits
    }
    
    /// 根据各区块当前状态构建角标配置
    private func makeBadgeConfig() -> AppBadgeConfig {
        var config = originalConfig
        config.showsBadge = showsBadgeCellItem.isOn
        config.showsTodayTodo = todayTodoCellItem.isOn
        config.includesOverdueTasks = overdueCellItem.isOn
        config.showsUncompletedHabits = unfinishedHabitsCellItem.isOn
        return config
    }
    
    // MARK: - 区块
    /// 构建区块。描述区块仅在数目取数完成后出现
    private func setupSectionControllers() {
        todayTodoSectionController.cellItems = todayTodoCellItems
        
        self.sectionControllers = [summarySectionController,
                                   badgeSectionController,
                                   todayTodoSectionController,
                                   unfinishedHabitsSectionController]
    }
    
    private func updateSummarySectionController() {
        summaryCellItem.attributedText = summaryDescription
        if summaryDescription != nil {
            summarySectionController.cellItems = [summaryCellItem]
        } else {
            summarySectionController.cellItems = nil
        }
    }
    
    /// 更新“今日待办任务”区块（开启时显示“包含已逾期任务”）
    private func updateTodayTodoSection() {
        todayTodoSectionController.cellItems = todayTodoCellItems
        adapter.performUpdate()
    }
    
    /// 今日待办任务区块内容
    private var todayTodoCellItems: [TPBaseTableCellItem] {
        return todayTodoCellItem.isOn
            ? [todayTodoCellItem, overdueCellItem]
            : [todayTodoCellItem]
    }

    // MARK: - 数目描述
    /// 异步获取各来源数目并更新描述。进入页面与开关变化时调用
    private func refreshSummary() {
        summaryGeneration += 1
        let generation = summaryGeneration
        let config = makeBadgeConfig()
        
        AppBadgeManager.shared.fetchCounts(with: config) { [weak self] items in
            guard let self = self, generation == self.summaryGeneration else {
                return
            }
            
            self.applySummary(self.summaryText(for: items, config: config))
        }
    }
    
    /// 应用描述文本。首次取数完成时插入描述区块，之后只更新内容
    private func applySummary(_ text: ASAttributedString) {
        summaryDescription = text
        updateSummarySectionController()
        adapter.performUpdate(with: .none)
    }
    
    /// 组织描述富文本。示例：角标将显示 5：今日待办任务 3，未完成习惯 2
    /// - Note: 数目使用主题主色，便于与描述正文区分
    private func summaryText(for items: [AppBadgeCountItem], config: AppBadgeConfig) -> ASAttributedString {
        guard config.showsBadge else {
            return resGetString("App badge is off").attributedString
        }
        
        guard !items.isEmpty else {
            return resGetString("No content selected, badge will not show").attributedString
        }
        
        let total = items.reduce(0) { $0 + $1.count }
        guard total > 0 else {
            return resGetString("Nothing left today, badge will not show").attributedString
        }
        
        /// 与角标写入保持一致的上限展示
        let maximumCount = AppBadgeManager.maxBadgeCount
        let totalText = total > maximumCount ? "\(maximumCount)+" : "\(total)"
        
        let numberColor: ASAttributedString.Attribute = .foreground(.primary)
        let totalString: ASAttributedString = "\(totalText, numberColor)"
        
        let separator = resGetString(", ")
        let details = items.filter { $0.count > 0 }
            .map { item -> ASAttributedString in
                return "\(item.title) \(item.count, numberColor)"
            }
            .joined(separator: separator)
        
        return .string(format: resGetString("Badge will show %@: %@"),
                       attributedParameters: [totalString, details])
    }
}
