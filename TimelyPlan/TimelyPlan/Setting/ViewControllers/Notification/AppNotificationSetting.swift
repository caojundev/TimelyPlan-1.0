//
//  AppNotificationSetting.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

import Foundation

/// 通知设置信息
struct AppNotificationSetting: Codable {
    
    /// 顶部每日提醒
    var reminder: ScheduledReminder?
    
    /// 是否开启每日提醒
    var shouldRemind: Bool? = false
    
    /// 定期规则关联的周中的天
    var weekdays: [Weekday]?
    
    /// 是否跳过中国法定节假日
    var skipChineseHolidays: Bool? = false
}
