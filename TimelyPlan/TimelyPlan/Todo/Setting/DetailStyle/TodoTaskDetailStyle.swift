//
//  TodoTaskDetailStyle.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/30.
//

import Foundation

/// 任务详情样式
enum TodoTaskDetailStyle: String, CaseIterable, Codable {
    /// 页面样式
    case page
    /// 弹窗样式
    case sheet

    /// 默认样式
    static let defaultStyle: TodoTaskDetailStyle = .page

    /// UI 上显示的名称
    var displayName: String {
        switch self {
        case .page:
            return resGetString("Page")
        case .sheet:
            return resGetString("Sheet")
        }
    }

    /// 预览图名称
    var iconName: String {
        switch self {
        case .page:
            return "todo_task_detailStyle_page"
        case .sheet:
            return "todo_task_detailStyle_sheet"
        }
    }
}
