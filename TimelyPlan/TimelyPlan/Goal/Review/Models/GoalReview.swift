//
//  GoalReview.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/18.
//

import Foundation

struct GoalReview: Codable {
    
    /// 诊断
    enum Diagnosis: String, Codable {
        case smooth  // 顺利
        case average // 一般
        case blocked // 受阻
    }

    /// 快照
    struct Snapshot: Codable {
        let taskID: UUID   // 任务 id
        let title: String  // 拷贝标题，改名不影响历史
        let amount: Int    // 有符号完成量
    }
    
    let identifier: String
    var occurredDate: Date      // 记录时刻
    var focusDuration: Duration // 专注时长（秒）
    var diagnosis: Diagnosis    // 诊断
    var state: Int              // 状态从 1 到 5
    var summary: String?        // 总结
    var snapshots: [Snapshot]?  // 快照数组
    var creationDate: Date?     // 创建日期
}
