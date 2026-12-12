//
//  AppSetting.swift
//  TimelyPlan
//
//  Created by caojun on 2026/3/28.
//

import Foundation

class AppSetting {
    
    enum Key: String, SettingKeyRepresentable {
        case isHapiticFeedbackOn
        case notificationConfig
        case badgeConfig
        
        static func keyPrefix() -> String? {
            return "AppSetting"
        }
    }

    /// 震动反馈开关
    @CloudStored(key: Key.isHapiticFeedbackOn.name, defaultValue: true)
    var isHapiticFeedbackOn: Bool
    
    /// 通知配置
    @CloudStored(key: Key.notificationConfig.name, defaultValue: AppNotificationConfig())
    var notificationConfig: AppNotificationConfig
    
    /// App 角标配置
    @CloudStored(key: Key.badgeConfig.name, defaultValue: AppBadgeConfig())
    var badgeConfig: AppBadgeConfig
    
    static let shared = AppSetting()
    
    private init() {}
    
    // MARK: - Observer
    func addObserver(_ observer: SettingAgentObserver, forKey key: Key) {
        KeyValueStorage.shared.addObserver(observer, forKey: key.name)
    }
}
