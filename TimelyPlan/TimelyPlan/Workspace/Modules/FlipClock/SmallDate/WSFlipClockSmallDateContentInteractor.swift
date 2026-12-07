//
//  WSFlipClockSmallDateContentInteractor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation

// MARK: - 内容交互器

/// 翻页时钟·小·日期的内容交互器。
///
/// 日期取系统当前时间，不依赖数据仓库；跨天由基类统一的零点刷新触发重新取数。
class WSFlipClockSmallDateContentInteractor: WSPluginContentInteractor {

    // MARK: - 取数
    /// 取数：展示当天日期
    override func fetchDataItem(completion: @escaping (WSPluginDataItem?) -> Void) {
        completion(WSFlipClockDataItem(date: Date()))
    }

    // MARK: - 预览数据
    /// 画廊预览数据：与仪表盘一致，展示当天日期
    override func previewDataItem() -> WSPluginDataItem? {
        return WSFlipClockDataItem(date: Date())
    }
}
