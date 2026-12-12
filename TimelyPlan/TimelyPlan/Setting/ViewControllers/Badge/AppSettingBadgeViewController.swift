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
        return cellItem
    }()
    
    lazy var badgeSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [showsBadgeCellItem]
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
        }
        
        return cellItem
    }()
    
    /// 包含已逾期任务
    lazy var overdueCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Include Overdue Tasks")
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
        return cellItem
    }()
    
    lazy var unfinishedHabitsSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [unfinishedHabitsCellItem]
        return sectionController
    }()
    
    // MARK: - 今日倒数日事项
    lazy var todayCountdownCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Today's Countdowns")
        return cellItem
    }()
    
    lazy var todayCountdownSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [todayCountdownCellItem]
        return sectionController
    }()
    
    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("App Badge")
        loadConfig()
        setupSectionControllers()
        setupActionsBar(actions: [saveAction])
    }
    
    override func clickSave() {
        let config = makeBadgeConfig()
        /// 角标配置改变时才保存
        if config != originalConfig {
            AppSetting.shared.badgeConfig = config
            /// TODO: 根据新的角标配置刷新 App 角标
        }
        
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - 配置
    /// 将进入页面时的角标配置应用到界面
    private func loadConfig() {
        showsBadgeCellItem.isOn = originalConfig.showsBadge
        todayTodoCellItem.isOn = originalConfig.showsTodayTodo
        overdueCellItem.isOn = originalConfig.includesOverdueTasks
        unfinishedHabitsCellItem.isOn = originalConfig.showsUnfinishedHabits
        todayCountdownCellItem.isOn = originalConfig.showsTodayCountdowns
    }
    
    /// 根据各区块当前状态构建角标配置
    private func makeBadgeConfig() -> AppBadgeConfig {
        var config = originalConfig
        config.showsBadge = showsBadgeCellItem.isOn
        config.showsTodayTodo = todayTodoCellItem.isOn
        config.includesOverdueTasks = overdueCellItem.isOn
        config.showsUnfinishedHabits = unfinishedHabitsCellItem.isOn
        config.showsTodayCountdowns = todayCountdownCellItem.isOn
        return config
    }
    
    // MARK: - 区块
    /// 构建区块
    private func setupSectionControllers() {
        todayTodoSectionController.cellItems = todayTodoCellItems
        
        self.sectionControllers = [badgeSectionController,
                                   todayTodoSectionController,
                                   unfinishedHabitsSectionController,
                                   todayCountdownSectionController]
        reloadData()
    }
    
    /// 更新“今日待办任务”区块（开启时显示“包含已逾期任务”）
    private func updateTodayTodoSection() {
        todayTodoSectionController.cellItems = todayTodoCellItems
        adapter.performSectionUpdate(forSectionObject: todayTodoSectionController)
    }
    
    /// 今日待办任务区块内容
    private var todayTodoCellItems: [TPBaseTableCellItem] {
        return todayTodoCellItem.isOn
            ? [todayTodoCellItem, overdueCellItem]
            : [todayTodoCellItem]
    }
}
