//
//  AppSettingNotificationViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/10.
//

import Foundation
import UIKit

/// 通知设置
class AppSettingNotificationViewController: BaseSettingViewController {
    
    /// 通知授权状态（nil 表示尚未检测）
    private var isAuthorized: Bool?
    
    /// 进入页面时的通知配置，用于配置界面及保存时判断是否发生变化
    private var originalConfig: AppNotificationConfig
    
    /// 当前选中的通知声音（nil 表示系统默认）
    private var sound: NotificationSound?
    
    override init() {
        originalConfig = AppSetting.shared.notificationConfig
        super.init()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// 通知权限未开启时的提示
    lazy var permissionDeniedSectionController: TPTableItemSectionController = {
        let cellItem = TPPermissionDeniedTableCellItem()
        cellItem.height = 260
        cellItem.title = resGetString("Allow Notifications")
        cellItem.subtitle = resGetString("Notifications need to be enabled to receive alerts about the task or focus session.")
        cellItem.imageName = "bell_badge_fill_80"
        
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = 0.0
        sectionController.cellItems = [cellItem]
        return sectionController
    }()

    /// 每日提醒
    lazy var reminderSectionController: ScheduledReminderEditSectionController = {
        let sectionController = ScheduledReminderEditSectionController(maximumAlarmsCount: 3)
        sectionController.headerItem.title = nil
        sectionController.headerItem.height = normalHeaderHeight
        
        let remindMeCellItem = sectionController.remindMeCellItem
        remindMeCellItem.autoResizable = true
        remindMeCellItem.imageName = nil
        remindMeCellItem.title = resGetString("Daily Reminder")
        remindMeCellItem.subtitle = resGetString("Daily summary of today's tasks at a fixed time")
        return sectionController
    }()
    
    /// 定期规则关联的周中的天
    lazy var daysOfWeekSectionController: RepeatDaysOfWeekSectionController = {
        let sectionController = RepeatDaysOfWeekSectionController()
        sectionController.headerItem.height = titleHeaderHeight
        sectionController.headerItem.padding = titleHeaderPadding
        sectionController.headerItem.title = resGetString("Frequency")
        sectionController.weekdaysCellItem.cellCornerRadius = .greatestFiniteMagnitude
        return sectionController
    }()
    
    /// 提醒任务中是否包含已逾期任务
    lazy var includeOverdueCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Include Overdue Tasks")
        return cellItem
    }()
    
    /// 提醒任务区块
    lazy var reminderTasksSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = titleHeaderHeight
        sectionController.headerItem.padding = titleHeaderPadding
        sectionController.headerItem.title = resGetString("Reminder Tasks")
        sectionController.cellItems = [includeOverdueCellItem]
        return sectionController
    }()
    
    /// 跳过中国法定节假日
    lazy var skipChineseHolidaysCellItem: TPSwitchTableCellItem = {
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Skip Chinese Public Holidays")
        return cellItem
    }()
    
    /// 节假日区块（无标题）
    lazy var holidaysSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.title = nil
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [skipChineseHolidaysCellItem]
        return sectionController
    }()
    
    /// 通知声音
    lazy var soundCellItem: TPImageInfoTextValueTableCellItem = { [weak self] in
        let cellItem = TPImageInfoTextValueTableCellItem(accessoryType: .disclosureIndicator)
        cellItem.autoResizable = false
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Notification Sound")
        cellItem.updater = {
            let name = NotificationSound.displayName(of: self?.sound)
            self?.soundCellItem.valueConfig = .valueText(name)
        }
        
        cellItem.didSelectHandler = {
            self?.editSound()
        }
        
        return cellItem
    }()
    
    /// 通知声音区块（底部独立区块）
    lazy var soundSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.title = nil
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [soundCellItem]
        return sectionController
    }()
    
    deinit {
        removeAppLifeCycleNotification()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("Notification")
        loadConfig()
        addAppLifeCycleNotification()
        checkAuthorization()
        setupActionsBar(actions: [saveAction])
    }
    
    override func appDidBecomeActive() {
        super.appDidBecomeActive()
        checkAuthorization()
    }
    
    override func clickSave() {
        let setting = makeNotificationConfig()
        /// 通知设置项改变时，保存并重新调度通知
        if setting != originalConfig {
            AppSetting.shared.notificationConfig = setting
            TaskNotificationScheduler.shared.refreshTasks()
        }
        
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - 配置
    /// 将进入页面时的通知配置应用到界面
    private func loadConfig() {
        let setting = originalConfig
        reminderSectionController.shouldRemind = setting.shouldRemind ?? false
        skipChineseHolidaysCellItem.isOn = setting.skipChineseHolidays ?? false
        
        /// 每日提醒（未配置时使用默认上午 09:00）
        reminderSectionController.reminder = setting.reminder ?? AppNotificationConfig.defaultReminder
        
        /// 定期规则关联的周中的天（未配置时使用周一到周五）
        let weekdays = setting.weekdays ?? []
        daysOfWeekSectionController.weekdays = weekdays.isEmpty ? AppNotificationConfig.defaultWeekdays : weekdays
        
        /// 提醒任务中是否包含已逾期任务
        includeOverdueCellItem.isOn = setting.includeOverdue ?? true
        
        /// 通知声音
        sound = setting.sound
    }
    
    /// 根据各区块当前状态构建通知配置
    private func makeNotificationConfig() -> AppNotificationConfig {
        var setting = originalConfig
        
        /// 每日提醒
        setting.shouldRemind = reminderSectionController.shouldRemind
        setting.reminder = reminderSectionController.reminder
        
        /// 定期规则关联的周中的天
        setting.weekdays = daysOfWeekSectionController.weekdays
        
        /// 跳过中国法定节假日
        setting.skipChineseHolidays = skipChineseHolidaysCellItem.isOn
        
        /// 提醒任务中是否包含已逾期任务
        setting.includeOverdue = includeOverdueCellItem.isOn
        
        /// 通知声音
        setting.sound = sound
        
        return setting
    }
    
    /// 编辑通知声音
    private func editSound() {
        let vc = NotificationSoundSelectViewController(sound: sound)
        vc.completion = { [weak self] sound in
            guard let self = self, self.sound != sound else {
                return
            }
            
            self.sound = sound
            self.adapter.reloadCell(forItem: self.soundCellItem, with: .none)
        }
        
        navigationController?.pushViewController(vc, animated: true)
    }
    
    // MARK: - 权限检测
    /// 检测通知权限（从系统设置返回后会自动重新检测）
    private func checkAuthorization() {
        TPNotificationService.isAuthorized { [weak self] authorized in
            self?.update(with: authorized)
        }
    }
    
    /// 根据通知授权状态刷新界面
    private func update(with authorized: Bool) {
        guard isAuthorized != authorized else {
            return
        }
        
        isAuthorized = authorized
        guard authorized else {
            self.sectionControllers = [permissionDeniedSectionController]
            reloadData()
            return
        }
        
        self.sectionControllers = [reminderSectionController,
                                   daysOfWeekSectionController,
                                   holidaysSectionController,
                                   reminderTasksSectionController,
                                   soundSectionController]
        reloadData()
    }
}
