//
//  AppDailyNotificationEvent.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

import Foundation

struct AppDailyNotificationEvent {
    
    /// 日期
    let date: Date
    
    /// 设置项中的提醒
    let reminder: ScheduledReminder
    
    /// 设置项中的通知声音（nil 表示系统默认）
    let sound: NotificationSound?
    
    /// 待办任务
    var todoTasks: [TodoTask]?
    
}

