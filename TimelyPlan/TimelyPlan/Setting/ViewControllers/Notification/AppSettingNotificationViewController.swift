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
    
    /// 通知配置（读写 AppSetting）
    private var notificationSetting: AppNotificationSetting {
        get {
            return AppSetting.shared.notificationSetting
        }
        
        set {
            AppSetting.shared.notificationSetting = newValue
        }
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
        sectionController.remindMeCellItem.title = resGetString("Daily Reminder")

        sectionController.shouldRemindDidChange = { [weak self] _ in
            self?.updateNotificationSetting()
        }
        
        sectionController.reminderDidChange = { [weak self] _ in
            self?.updateNotificationSetting()
        }
        
        return sectionController
    }()
    
    /// 定期规则关联的周中的天
    lazy var daysOfWeekSectionController: RepeatDaysOfWeekSectionController = { [weak self] in
        let sectionController = RepeatDaysOfWeekSectionController()
        sectionController.headerItem.height = titleHeaderHeight
        sectionController.headerItem.padding = titleHeaderPadding
        sectionController.headerItem.title = resGetString("Frequency")
        
        sectionController.weekdaysDidChange = { [weak self] _ in
            self?.updateNotificationSetting()
        }
        
        return sectionController
    }()
    
    /// 跳过中国法定节假日
    lazy var skipChineseHolidaysCellItem: TPSwitchTableCellItem = { [weak self] in
        let cellItem = TPSwitchTableCellItem()
        cellItem.height = defaultCellHeight
        cellItem.title = resGetString("Skip Chinese Public Holidays")
        cellItem.valueChanged = { [weak self] _ in
            self?.updateNotificationSetting()
        }
        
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
    
    deinit {
        removeAppLifeCycleNotification()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("Notification")
        loadSetting()
        addAppLifeCycleNotification()
        checkAuthorization()
        setupActionsBar(actions: [saveAction])
    }
    
    override func appDidBecomeActive() {
        super.appDidBecomeActive()
        checkAuthorization()
    }
    
    override func clickSave() {
        updateNotificationSetting()
        navigationController.popViewController(animated: true)
    }
    
    // MARK: - 配置
    /// 读取通知配置并应用到界面
    private func loadSetting() {
        let setting = AppSetting.shared.notificationSetting
        reminderSectionController.shouldRemind = setting.shouldRemind ?? false
        skipChineseHolidaysCellItem.isOn = setting.skipChineseHolidays ?? false
        
        /// 每日提醒（未配置时使用默认上午 09:00）
        reminderSectionController.reminder = setting.reminder ?? AppNotificationSetting.defaultReminder
        
        /// 定期规则关联的周中的天（未配置时使用周一到周五）
        let weekdays = setting.weekdays ?? []
        daysOfWeekSectionController.weekdays = weekdays.isEmpty ? AppNotificationSetting.defaultWeekdays : weekdays
    }
    
    /// 根据各区块当前状态构建并保存通知配置
    private func updateNotificationSetting() {
        var setting = notificationSetting
        
        /// 每日提醒
        setting.shouldRemind = reminderSectionController.shouldRemind
        setting.reminder = reminderSectionController.reminder
        
        /// 定期规则关联的周中的天
        setting.weekdays = daysOfWeekSectionController.weekdays
        
        /// 跳过中国法定节假日
        setting.skipChineseHolidays = skipChineseHolidaysCellItem.isOn
        
        notificationSetting = setting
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
                                   holidaysSectionController]
        reloadData()
    }
}
