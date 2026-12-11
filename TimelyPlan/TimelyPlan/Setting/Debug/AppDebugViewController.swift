//
//  AppDebugViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/11.
//

#if DEBUG

import Foundation
import UIKit

/// 调试工具页（仅 Debug）
class AppDebugViewController: BaseSettingViewController {
    
    /// 图标配置
    lazy var imageConfig: TPImageAccessoryConfig = {
        var config = TPImageAccessoryConfig()
        config.shouldRenderImageWithColor = false
        config.size = .size(9)
        return config
    }()
    
    /// 本地通知预览
    lazy var notificationPreviewCellItem: TPImageInfoTableCellItem = {
        let cellItem = TPImageInfoTableCellItem(accessoryType: .disclosureIndicator)
        cellItem.imageConfig = imageConfig
        cellItem.imageName = "setting_notification_32"
        cellItem.title = "Local Notification Preview"
        cellItem.didSelectHandler = { [weak self] in
            self?.clickNotificationPreview()
        }
        
        return cellItem
    }()
    
    lazy var notificationSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [notificationPreviewCellItem]
        return sectionController
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Debug"
        self.sectionControllers = [notificationSectionController]
        self.reloadData()
    }
    
    // MARK: - 事件
    private func clickNotificationPreview() {
        let vc = LocalNotificationPreviewViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

#endif
