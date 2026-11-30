//
//  WSCountdownSmallSelectedPluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/15.
//

import Foundation
import UIKit

// MARK: - 配置

/// 倒数日·小·自选的配置
struct WSCountdownSelectedConfiguration: Codable {
    
    /// 用户选择的倒数日事项标识
    var eventIdentifier: String?
}

// MARK: - 组件提供者

/// 倒数日·小·自选。展示用户自己选择的一个倒数日事件。
class WSCountdownSmallSelectedPluginProvider: WSPluginProvider {
    
    /// 插件类型
    var type: WSPluginType {
        return .Countdown.smallSelected
    }
    
    /// 该组件尺寸
    var size: WSPluginSize {
        return .small
    }
    
    /// 创建该组件内容视图
    func makeContentView() -> WSPluginContentView {
        return WSCountdownSmallCardContentView()
    }

    func makeContentInteractor(plugin: WSPlugin, context: WSPluginContext) -> WSPluginContentInteractor {
        return WSCountdownSmallSelectedContentInteractor(plugin: plugin, context: context)
    }
    
    /// 未选择倒数日时的空白视图，并在空白态提供配置入口
    func makeEmptyPlaceholderView() -> UIView? {
        var configuration = WSPluginEmptyPlaceholderConfiguration()
        configuration.iconName = "plugin_empty_countdown_32"
        configuration.title = resGetString("No Countdown Selected")
        return WSPluginDefaultEmptyPlaceholderView(configuration: configuration)
    }
    
    func makeConfigViewController(plugin: WSPlugin) -> (UIViewController & WSPluginConfigurable)? {
        return WSCountdownSmallSelectedConfigViewController(plugin: plugin)
    }
}
