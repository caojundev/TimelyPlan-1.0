//
//  WSFlipClockMediumTimePluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation
import UIKit

// MARK: - 组件提供者

/// 翻页时钟·中·时间。以左右两张翻页卡片展示时与分，中间以冒号分隔。
class WSFlipClockMediumTimePluginProvider: WSPluginProvider {

    /// 插件类型
    var type: WSPluginType {
        return .FlipClock.mediumTime
    }

    /// 创建该组件内容视图
    func makeContentView() -> WSPluginContentView {
        return WSFlipClockMediumTimeContentView()
    }

    func makeContentInteractor(plugin: WSPlugin, context: WSPluginContext) -> WSPluginContentInteractor {
        return WSFlipClockMediumTimeContentInteractor(plugin: plugin, context: context)
    }
}
