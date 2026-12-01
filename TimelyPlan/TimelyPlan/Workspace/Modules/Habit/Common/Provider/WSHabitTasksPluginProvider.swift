//
//  WSHabitTasksPluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/26.
//

import Foundation
import UIKit

// MARK: - 展示条数

/// 习惯任务组件的展示条数。
enum WSHabitTaskItemCount {
    
    /// 小号组件的展示条数
    static let small = 3
    
    /// 小号网格组件的展示条数
    static let smallGrid = 4
    
    /// 中号列表组件的展示条数
    static let mediumList = 3
    
    /// 中号月活动状态列表组件
    static let mediumMonthActivityList = 2
    
    /// 中号网格组件的展示条数
    static let mediumGrid = 4
    
    /// 大号列表组件的展示条数
    static let largeList = 6
    
    /// 大号月活动状态列表组件
    static let largeMonthActivityList = 4
    
    /// 大号网格组件的展示条数
    static let largeGrid = 8
}

// MARK: - 组件提供者基类

/// 习惯任务组件提供者基类。
///
/// 各尺寸组件只需声明「类型 + 展示条数 + 内容视图」，
/// 取数、交互与配置入口由基类统一提供；展示内容由配置中选择的习惯决定。
class WSHabitTasksPluginProvider: WSPluginProvider {
    
    /// 插件类型
    let type: WSPluginType
    
    /// 最多展示的习惯任务数目
    let itemCount: Int
    
    init(type: WSPluginType, itemCount: Int) {
        self.type = type
        self.itemCount = itemCount
    }
    
    /// 该组件尺寸
    var size: WSPluginSize {
        return type.size
    }
    
    /// 内容视图由各尺寸子类提供
    func makeContentView() -> WSPluginContentView {
        fatalError("Subclass must override makeContentView()")
    }
    
    func makeContentInteractor(plugin: WSPlugin, context: WSPluginContext) -> WSPluginContentInteractor {
        return WSHabitTaskContentInteractor(plugin: plugin,
                                            context: context,
                                            maximumItemCount: itemCount)
    }
    
    /// 没有选中或选中的习惯均失效时，沿用习惯模块的空白文案
    func makeEmptyPlaceholderConfiguration() -> WSPluginEmptyPlaceholderConfiguration? {
        var configuration = WSPluginEmptyPlaceholderConfiguration()
        configuration.iconName = "plugin_empty_habit_32"
        configuration.title = resGetString("No Habit Selected")
        return configuration
    }
    
    /// 由用户选择要展示的习惯任务，最多可选择与展示条数相同的数目
    func makeConfigViewController(plugin: WSPlugin) -> (UIViewController & WSPluginConfigurable)? {
        return WSHabitSelectedTasksConfigViewController(plugin: plugin,
                                                        maximumSelectionCount: itemCount)
    }
}
