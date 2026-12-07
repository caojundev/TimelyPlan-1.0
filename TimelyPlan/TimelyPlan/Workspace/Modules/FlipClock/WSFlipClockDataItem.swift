//
//  WSFlipClockDataItem.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation

// MARK: - 数据条目

/// 翻页时钟组件数据。
///
/// 承载日期展示所需的日期本身。内容视图只依赖该数据渲染，不自行读取系统时间；
/// 跨天刷新由内容交互器统一触发重新取数。
class WSFlipClockDataItem: NSObject, WSPluginDataItem {

    /// 待展示的日期
    let date: Date

    init(date: Date) {
        self.date = date
        super.init()
    }
}
