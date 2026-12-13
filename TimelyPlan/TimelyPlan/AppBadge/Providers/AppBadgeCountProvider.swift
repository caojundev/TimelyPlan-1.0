//
//  AppBadgeCountProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/12.
//

import Foundation

/// App 角标的计数来源
///
/// 每个数据来源（待办、习惯、倒数日……）实现一个，由 `AppBadgeManager` 强引用持有。
/// 新增来源只需实现本协议并注册到 `AppBadgeManager`，角标刷新、防抖、写入逻辑均无需改动。
protocol AppBadgeCountProvider: AnyObject {
    
    /// 来源标识，用于日志排查
    var identifier: String { get }
    
    /// 设置页描述中展示的来源名称，随系统语言本地化
    var summaryTitle: String { get }
    
    /// 当前配置下是否参与统计。返回 false 时不发起任何取数，避免无用的数据库查询
    func isEnabled(in config: AppBadgeConfig) -> Bool
    
    /// 异步取数，必须且只回调一次
    func fetchCount(with config: AppBadgeConfig, completion: @escaping (Int) -> Void)
    
    /// 注册数据变更监听。`onChange` 仅在需要刷新角标时调用，由提供方弱引用持有，无需手动解绑
    func startObservingChanges(_ onChange: @escaping () -> Void)
}
