//
//  WSTodoUserListTasksPluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/11/6.
//

import Foundation
import UIKit

// MARK: - 组件提供者基类

/// 待办自选用户清单任务组件提供者基类。
///
/// 各尺寸组件只需声明「类型 + 布局」，用户清单任务的取数与配置由基类统一提供。
class WSTodoUserListTasksPluginProvider: WSTodoGroupTasksPluginProvider {
    
    override func makeEmptyPlaceholderConfiguration() -> WSPluginEmptyPlaceholderConfiguration? {
        var configuration = WSPluginEmptyPlaceholderConfiguration()
        configuration.iconName = "plugin_empty_todo_list_32"
        configuration.title = resGetString("No List Selected")
        return configuration
    }
    
    override func makeContentInteractor(plugin: WSPlugin,
                                       context: WSPluginContext) -> WSPluginContentInteractor {
        return WSTodoUserListTasksContentInteractor(plugin: plugin,
                                                    context: context,
                                                    maximumItemCount: layoutConfiguration.itemCount,
                                                    option: [.schedule, .step])
    }
    
    /// 由用户单选要展示的清单
    override func makeConfigViewController(plugin: WSPlugin) -> (UIViewController & WSPluginConfigurable)? {
        return WSTodoListSingleSelectionConfigViewController(plugin: plugin)
    }
}
