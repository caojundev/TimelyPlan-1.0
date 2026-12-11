//
//  AppNotificationSetting.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

import Foundation

/// 通知设置信息
struct AppNotificationSetting: Codable {
    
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
    var reminder: ScheduledReminder? = AppNotificationSetting.defaultReminder
    
    /// 是否开启每日提醒
    var shouldRemind: Bool? = false
    
    /// 定期规则关联的周中的天
    var weekdays: [Weekday]? = AppNotificationSetting.defaultWeekdays
    
    /// 是否跳过中国法定节假日
    var skipChineseHolidays: Bool? = false
}
