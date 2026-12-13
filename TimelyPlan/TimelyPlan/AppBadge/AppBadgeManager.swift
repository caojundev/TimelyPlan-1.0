//
//  AppBadgeManager.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/12.
//

import Foundation
import UIKit
import UserNotifications

/// App 角标调度器
///
/// 聚合各 `AppBadgeCountProvider` 的计数，并作为唯一写入系统角标的出口：
/// - 配置变化、数据变化、回到前台、跨天时自动刷新
/// - 防抖合并高频变更，丢弃过期结果
/// - 仅在计数变化时写入系统，避免无意义调用
final class AppBadgeManager: NSObject {
    
    // MARK: - 单例
    static let shared = AppBadgeManager()
    
    // MARK: - 配置
    /// 角标显示上限
    static let maxBadgeCount = 99
    
    /// 数据变更合并间隔（秒）
    private let debounceInterval: TimeInterval = 0.3
    
    // MARK: - 状态
    /// 计数来源。delegate 均为弱引用，必须在此强持有
    private var providers: [AppBadgeCountProvider] = []
    
    private var debounceWorkItem: DispatchWorkItem?
    
    /// 刷新令牌，用于丢弃晚到的旧结果
    private var generation = 0
    
    /// 已写入系统的角标值
    private var appliedCount: Int?
    
    /// 上一次生效的配置，用于识别开关由关到开的权限申请时机
    private var lastConfig: AppBadgeConfig?
    
    private var isStarted = false
    
    private override init() {
        super.init()
    }
    
    // MARK: - 启动
    /// 启动角标管理
    /// - Note: 需在数据仓库（`HandyRecord`）初始化完成后调用，否则变更监听与取数会失败
    func start() {
        guard !isStarted else {
            return
        }
        
        isStarted = true
        lastConfig = AppSetting.shared.badgeConfig
        
        providers = [AppBadgeTodoProvider(),
                     AppBadgeHabitProvider()]
        
        /// 角标配置保存后自动生效
        AppSetting.shared.addObserver(self, forKey: .badgeConfig)
        
        /// 跨天重新统计
        TPMidnightScheduler.shared.addUpdater(self)
        
        /// 回到前台时数据与日期都可能变化
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(applicationDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification,
                                               object: nil)
        
        for provider in providers {
            provider.startObservingChanges { [weak self] in
                self?.setNeedsRefresh()
            }
        }
        
        refreshImmediately()
    }
    
    // MARK: - 刷新
    /// 立即刷新，跳过防抖
    func refreshImmediately() {
        cancelDebounce()
        performRefresh()
    }
    
    /// 请求刷新，高频变更会被合并
    func setNeedsRefresh() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.setNeedsRefresh()
            }
            return
        }
        
        cancelDebounce()
        
        let workItem = DispatchWorkItem { [weak self] in
            self?.performRefresh()
        }
        debounceWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + debounceInterval,
                                      execute: workItem)
    }
    
    private func cancelDebounce() {
        debounceWorkItem?.cancel()
        debounceWorkItem = nil
    }
    
    private func performRefresh() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.performRefresh()
            }
            return
        }
        
        /// 每次刷新递增令牌，晚到的旧结果直接丢弃
        generation += 1
        let token = generation
        
        let config = AppSetting.shared.badgeConfig
        let wasShowsBadge = lastConfig?.showsBadge ?? false
        lastConfig = config
        
        /// 关闭角标时立即清零，且不发起任何取数
        guard config.showsBadge else {
            applyBadgeCount(0)
            return
        }
        
        if !wasShowsBadge {
            requestBadgeAuthorizationIfNeeded()
        }
        
        /// 只对参与统计的来源取数
        let enabledProviders = providers.filter { $0.isEnabled(in: config) }
        guard !enabledProviders.isEmpty else {
            applyBadgeCount(0)
            return
        }
        
        let aggregator = AppBadgeCountAggregator()
        let group = DispatchGroup()
        
        for provider in enabledProviders {
            group.enter()
            provider.fetchCount(with: config) { count in
                aggregator.add(count)
                group.leave()
            }
        }
        
        group.notify(queue: .main) { [weak self] in
            guard let self = self, token == self.generation else {
                return
            }
            
            self.applyBadgeCount(aggregator.total)
        }
    }
    
    /// 写入系统角标
    private func applyBadgeCount(_ count: Int) {
        let value = min(max(count, 0), Self.maxBadgeCount)
        guard value != appliedCount else {
            return
        }
        
        appliedCount = value
        
        if #available(iOS 16.0, *) {
            #warning("iOS 16.0 设置角标")
//            UNUserNotificationCenter.current().setBadgeCount(value)
        } else {
            UIApplication.shared.applicationIconBadgeNumber = value
        }
    }
    
    /// iOS 16 起写入角标需要通知的 badge 授权，开关由关到开时按需申请
    private func requestBadgeAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .notDetermined:
                TaskNotificationManager.shared.requestAuthorization { [weak self] granted in
                    guard granted else {
                        debugPrint("AppBadgeManager: 未获得通知权限，角标无法显示")
                        return
                    }
                    
                    /// 授权后重新写入一次
                    DispatchQueue.main.async {
                        self?.appliedCount = nil
                        self?.refreshImmediately()
                    }
                }
            case .denied:
                debugPrint("AppBadgeManager: 通知权限被拒绝，角标无法显示")
            default:
                break
            }
        }
    }
    
    // MARK: - 计数明细
    /// 获取当前配置下各来源的数目，供设置页展示，与角标刷新、写入互不影响
    /// - Note: 结果在主线程回调；角标关闭或未选择任何来源时回调空数组
    func fetchCounts(with config: AppBadgeConfig,
                     completion: @escaping ([AppBadgeCountItem]) -> Void) {
        let notify: ([AppBadgeCountItem]) -> Void = { items in
            if Thread.isMainThread {
                completion(items)
            } else {
                DispatchQueue.main.async {
                    completion(items)
                }
            }
        }
        
        guard config.showsBadge else {
            notify([])
            return
        }
        
        /// 只对参与统计的来源取数
        let enabledProviders = providers.filter { $0.isEnabled(in: config) }
        guard !enabledProviders.isEmpty else {
            notify([])
            return
        }
        
        let counts = AppBadgeCountDetailCounts()
        let group = DispatchGroup()
        
        for provider in enabledProviders {
            group.enter()
            provider.fetchCount(with: config) { count in
                counts.set(count, for: provider.identifier)
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            /// 按注册顺序返回，保证描述文本中的顺序稳定
            let items = enabledProviders.map { provider in
                AppBadgeCountItem(identifier: provider.identifier,
                                  title: provider.summaryTitle,
                                  count: counts.count(for: provider.identifier))
            }
            notify(items)
        }
    }
    
    // MARK: - 应用生命周期
    @objc private func applicationDidBecomeActive() {
        setNeedsRefresh()
    }
}

// MARK: - SettingAgentObserver
extension AppBadgeManager: SettingAgentObserver {
    
    func settingAgentDidChangeValue(for keyName: String) {
        /// 配置保存后立即生效
        refreshImmediately()
    }
}

// MARK: - TPMidnightUpdatable
extension AppBadgeManager: TPMidnightUpdatable {
    
    func updateAtMidnight() {
        refreshImmediately()
    }
}

// MARK: - 计数聚合

/// 各来源计数汇总，回调可能来自不同线程，故加锁保护
private final class AppBadgeCountAggregator {
    
    private let lock = NSLock()
    
    private var value = 0
    
    func add(_ count: Int) {
        lock.lock()
        value += max(count, 0)
        lock.unlock()
    }
    
    var total: Int {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}

// MARK: - 单个来源计数

/// 单个角标来源的计数明细
struct AppBadgeCountItem {
    
    /// 来源标识
    let identifier: String
    
    /// 来源名称，用于设置页展示
    let title: String
    
    /// 该来源的数目
    let count: Int
}

/// 各来源明细计数，回调可能来自不同线程，故加锁保护
private final class AppBadgeCountDetailCounts {
    
    private let lock = NSLock()
    
    private var values: [String: Int] = [:]
    
    func set(_ count: Int, for identifier: String) {
        lock.lock()
        values[identifier] = max(count, 0)
        lock.unlock()
    }
    
    func count(for identifier: String) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return values[identifier] ?? 0
    }
}
