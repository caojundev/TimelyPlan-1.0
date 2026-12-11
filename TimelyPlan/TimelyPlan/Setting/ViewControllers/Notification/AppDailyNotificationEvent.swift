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

/*
 1. 根据 AppNotificationSetting 的 weekdays 以及 skipChineseHolidays 计算从今天开始到下周的今天截止这 7 天的待通知日期数组 [Date]，如果数目大于 3 个则获取前 3 个日期
 2. 根据日期、设置项中的提醒以及获取的 date 当日待办任务组合 AppNotificationEvent 事项
 3. TodoRepository 实现获取的 date 当日待办任务（未完成），添加一个参数表示是否包含今日之前已逾期但未完成的任务（默认为true）
 3. AppDailyNotificationEvent 实现 LocalNotifiable 协议
 */
