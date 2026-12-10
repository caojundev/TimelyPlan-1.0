//
//  AppLinkUtil.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/10.
//

import Foundation
import UIKit

/// 全局链接打开工具
class AppLinkUtil {
    
    /// 打开链接
    /// - Parameters:
    ///   - link: 链接字符串，支持 http/https 及自定义 scheme；空字符串会被忽略
    ///   - completion: 打开结果回调（可选）
    /// - Returns: 是否成功发起打开请求
    @discardableResult
    static func open(_ link: String?, completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(url(with: link), completion: completion)
    }
    
    /// 打开链接
    /// - Parameters:
    ///   - url: 链接地址
    ///   - completion: 打开结果回调（可选）
    /// - Returns: 是否成功发起打开请求
    @discardableResult
    static func open(_ url: URL?, completion: ((Bool) -> Void)? = nil) -> Bool {
        guard let url = url, UIApplication.shared.canOpenURL(url) else {
            return false
        }
        
        UIApplication.shared.open(url, options: [:]) { success in
            completion?(success)
        }
        
        return true
    }
    
    /// 通过链接字符串创建链接地址（空字符串返回 nil）
    static func url(with link: String?) -> URL? {
        guard let link = link?.trimmingCharacters(in: .whitespacesAndNewlines),
              !link.isEmpty else {
            return nil
        }
        
        return URL(string: link)
    }
}

// MARK: - 常用链接
extension AppLinkUtil {
    
    /// 打开 App Store 应用详情页
    @discardableResult
    static func openAppStoreDetail(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(AppConfig.detailLink, completion: completion)
    }
    
    /// 打开撰写评价页
    @discardableResult
    static func openWriteReview(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(AppConfig.reviewLink, completion: completion)
    }
    
    /// 打开管理订阅页
    @discardableResult
    static func openManageSubscriptions(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(AppConfig.subscriptionLink, completion: completion)
    }
    
    /// 打开服务条款
    @discardableResult
    static func openTerms(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(AppConfig.termsLink, completion: completion)
    }
    
    /// 打开隐私政策
    @discardableResult
    static func openPrivacyPolicy(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(AppConfig.privacyLink, completion: completion)
    }
    
    /// 打开系统设置页
    @discardableResult
    static func openSystemSettings(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(UIApplication.openSettingsURLString, completion: completion)
    }
    
    /// 打开备案号查询网站
    @discardableResult
    static func openRecordNumber(completion: ((Bool) -> Void)? = nil) -> Bool {
        return open(AppConfig.recordNumberLink, completion: completion)
    }
}
