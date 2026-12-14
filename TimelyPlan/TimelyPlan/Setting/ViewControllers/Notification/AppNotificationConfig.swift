//
//  AppNotificationConfig.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

import Foundation

/// 通知配置信息
struct AppNotificationConfig: Codable, Equatable {
    
    /// 默认每日提醒时间（上午 09:00）
    static var defaultReminder: ScheduledReminder {
        let alarm = TaskAlarm(daysAbsolute: (0, 9 * 60 * 60))
        return ScheduledReminder(alarms: [alarm])
    }
    
    /// 默认定期规则关联的周中的天（周一到周五）
    static var defaultWeekdays: [Weekday] {
        return [.monday, .tuesday, .wednesday, .thursday, .friday]
    }
    
    /// 顶部每日提醒
    var reminder: ScheduledReminder? = AppNotificationConfig.defaultReminder
    
    /// 是否开启每日提醒
    var shouldRemind: Bool? = false
    
    /// 定期规则关联的周中的天
    var weekdays: [Weekday]? = AppNotificationConfig.defaultWeekdays
    
    /// 是否跳过中国法定节假日
    var skipChineseHolidays: Bool? = false
    
    /// 提醒任务中是否包含今日之前已逾期但未完成的任务
    var includeOverdue: Bool? = true
    
    /// 通知声音（nil 表示系统默认）
    var sound: NotificationSound?
    
    // MARK: - Equatable
    static func == (lhs: AppNotificationConfig,
                    rhs: AppNotificationConfig) -> Bool {
        return lhs.reminder == rhs.reminder &&
               lhs.shouldRemind == rhs.shouldRemind &&
               lhs.weekdays == rhs.weekdays &&
               lhs.skipChineseHolidays == rhs.skipChineseHolidays &&
               lhs.includeOverdue == rhs.includeOverdue &&
               lhs.sound == rhs.sound
    }
}
