//
//  WSFlipClockSmallDatePluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation
import UIKit

// MARK: - 组件提供者

/// 翻页时钟·小·日期。以翻页卡片展示当天日期。
class WSFlipClockSmallDatePluginProvider: WSPluginProvider {

    /// 插件类型
    var type: WSPluginType {
        return .FlipClock.smallDate
    }

    /// 创建该组件内容视图
    func makeContentView() -> WSPluginContentView {
        return WSFlipClockSmallDateContentView()
    }

    func makeContentInteractor(plugin: WSPlugin, context: WSPluginContext) -> WSPluginContentInteractor {
        return WSFlipClockSmallDateContentInteractor(plugin: plugin, context: context)
    }
}
