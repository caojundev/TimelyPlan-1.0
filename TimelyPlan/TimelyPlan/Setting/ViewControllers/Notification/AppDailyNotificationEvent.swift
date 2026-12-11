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
    
    /// 待办任务
    var todoTasks: [TodoTask]?
    
}

