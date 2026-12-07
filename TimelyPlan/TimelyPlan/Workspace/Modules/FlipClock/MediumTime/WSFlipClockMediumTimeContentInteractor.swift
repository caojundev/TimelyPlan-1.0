//
//  WSFlipClockMediumTimeContentInteractor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation

// MARK: - 内容交互器

/// 翻页时钟·中·时间的内容交互器。
///
/// 时间取系统当前时间，不依赖数据仓库；除基类统一的零点刷新外，
/// 另由 `TPMinuteUpdater` 按整分钟对齐触发重新取数，保证展示的时分始终跟随系统时间。
/// 分钟刷新仅在组件展示期间运行：单元格移出屏幕或复用时停止，重新展示时恢复。
class WSFlipClockMediumTimeContentInteractor: WSPluginContentInteractor {

    /// 分钟刷新。进入后台自动停止，回到前台自动重启
    private let minuteUpdater = TPMinuteUpdater()

    /// 分钟刷新是否已开启，避免重复启动
    private var isUpdating = false

    deinit {
        minuteUpdater.stop()
    }

    // MARK: - 展示生命周期
    /// 开始展示：开启分钟刷新。画廊展示固定预览数据，无需刷新
    override func startUpdating() {
        super.startUpdating()

        guard context == .dashboard, !isUpdating else {
            return
        }

        isUpdating = true
        minuteUpdater.start { [weak self] in
            self?.forceReload()
        }
    }

    /// 停止展示：停止分钟刷新
    override func stopUpdating() {
        super.stopUpdating()

        guard isUpdating else {
            return
        }

        isUpdating = false
        minuteUpdater.stop()
    }

    // MARK: - 取数
    /// 取数：展示当前时间
    override func fetchDataItem(completion: @escaping (WSPluginDataItem?) -> Void) {
        completion(WSFlipClockDataItem(date: Date()))
    }

    // MARK: - 预览数据
    /// 画廊预览数据：与仪表盘一致，展示当前时间
    override func previewDataItem() -> WSPluginDataItem? {
        return WSFlipClockDataItem(date: Date())
    }
}
