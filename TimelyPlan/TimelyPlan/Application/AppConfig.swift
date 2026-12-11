//
//  AppConfig.swift
//  TimelyPlan
//
//  Created by caojun on 2023/9/16.
//

import Foundation

struct AppConfig {
    
    /// 应用id
    static let appId = "6736433478"
        
    static var detailLink: String {
        return String(format: AppStoreLinks.appDetailFormat, appId)
    }
    
    static var reviewLink: String {
        return String(format: AppStoreLinks.writeReviewFormat, appId)
    }
    
    static var subscriptionLink: String {
        return String(format: AppStoreLinks.manageSubscriptions, appId)
    }
    
    // MARK: - 法务链接
#warning("TODO: 待补充正式链接")
    /// 服务条款链接
    static let termsLink = ""
    
#warning("TODO: 待补充正式链接")
    /// 隐私政策链接
    static let privacyLink = ""
    
    // MARK: - 备案信息
#warning("TODO: 待补充正式备案号")
    /// 备案号
    static let recordNumber = "粤ICP备2026202761"
    
    /// 备案号查询链接
    static let recordNumberLink = "https://beian.miit.gov.cn"
    
    // MARK: - 内购
    /// 内购商品配置
    struct IAP {
        
        /// 订阅分组：月/年同组才会互斥，任一生效即视为开通 `premium`
        static let group = "premium"
        
        /// 月订阅和 Product ID
        static let monthly = "com.caojun.TimelyPlan.monthly"
        
        /// 年订阅 Product ID
        static let yearly = "com.caojun.TimelyPlan.yearly"
        
        /// 永久买断 Product ID
        static let lifetime = "com.caojun.TimelyPlan.lifetime"
    }
}

/// AppStore 相关链接管理
struct AppStoreLinks {
    
    /// 管理订阅页面链接
    static let manageSubscriptions = "https://apps.apple.com/account/subscriptions"
    
    /// App Store 应用详情链接格式
    static let appDetailFormat = "https://itunes.apple.com/app/id%@"
    
    /// 写评论链接格式
    static let writeReviewFormat = "https://itunes.apple.com/app/id%@?action=write-review"
}

/// 布局尺寸常量
struct AppLayout {
    
    /// 弹窗尺寸
    struct Popover {
        static let preferredContentWidth = 400.0
        static let preferredContentSize = CGSize(width: preferredContentWidth, height: 320.0)
        
        static let mini = CGSize(width: preferredContentWidth, height: 280.0)
        static let small = CGSize(width: preferredContentWidth, height: 320.0)
        static let medium = CGSize(width: preferredContentWidth, height: 480.0)
        static let large = CGSize(width: preferredContentWidth, height: 640.0)
        static let extraLarge = CGSize(width: preferredContentWidth, height: 740.0)
    }
    
    /// 单元格
    struct Cell {
        /// 选项卡菜单圆角半径
        static let segmentedMenuCornerRadius = 14.0
        
        static let insetGroupedCornerRadius = 8.0
    }
    
    /// 指示器
    struct Indicator {
        static let mediumSize = CGSize(width: 16.0, height: 16.0)
    }
}
