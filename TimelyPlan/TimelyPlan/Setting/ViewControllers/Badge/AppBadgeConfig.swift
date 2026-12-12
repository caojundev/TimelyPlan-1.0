//
//  AppBadgeConfig.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/12.
//

import Foundation

/// App 角标配置信息
struct AppBadgeConfig: Codable, Equatable {
    
    /// 显示 App 角标
    var showsBadge: Bool = true
    
    /// 今日待办任务
    var showsTodayTodo: Bool = true
    
    /// 包含已逾期任务
    var includesOverdueTasks: Bool = true
    
    /// 今日未完成习惯
    var showsUnfinishedHabits: Bool = true
    
    /// 今日倒数日事项
    var showsTodayCountdowns: Bool = false
}
