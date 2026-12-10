//
//  AppSettingAboutViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/10.
//

import Foundation
import UIKit

/// 关于页面：应用图标 + 版本号 / 服务条款 / 隐私政策 / 备案号
class AppSettingAboutViewController: BaseSettingViewController {
    
    /// 表头尺寸（宽度变化后需要重新设置 tableHeaderView）
    private var headerViewSize: CGSize = .zero
    
    // MARK: - 表头
    private lazy var headerView: AppSettingAboutHeaderView = {
        let headerView = AppSettingAboutHeaderView()
        headerView.imageName = "LaunchLogo"
        return headerView
    }()
    
    // MARK: - 版本号
    lazy var versionCellItem: TPDefaultInfoTextValueTableCellItem = {
        let cellItem = TPDefaultInfoTextValueTableCellItem()
        cellItem.selectionStyle = .none
        cellItem.title = resGetString("Version")
        let valueConfig = TPTextAccessoryConfig.valueText("V\(Bundle.main.releaseVersion)")
        valueConfig.valueMargins = UIEdgeInsets(right: 16.0)
        cellItem.valueConfig = valueConfig
        return cellItem
    }()
    
    // MARK: - 服务条款
    lazy var termsCellItem: TPDefaultInfoTextValueTableCellItem = {
        let cellItem = TPDefaultInfoTextValueTableCellItem(accessoryType: .disclosureIndicator)
        cellItem.title = resGetString("Terms of Service")
        cellItem.didSelectHandler = { [weak self] in
            self?.clickTerms()
        }
        return cellItem
    }()
    
    // MARK: - 隐私政策
    lazy var privacyCellItem: TPDefaultInfoTextValueTableCellItem = {
        let cellItem = TPDefaultInfoTextValueTableCellItem(accessoryType: .disclosureIndicator)
        cellItem.title = resGetString("Privacy Policy")
        cellItem.didSelectHandler = { [weak self] in
            self?.clickPrivacy()
        }
        return cellItem
    }()
    
    // MARK: - 备案号
    lazy var recordNumberCellItem: TPDefaultInfoTextValueTableCellItem = {
        let cellItem = TPDefaultInfoTextValueTableCellItem(accessoryType: .disclosureIndicator)
        cellItem.title = resGetString("ICP Filing Number")
        let valueConfig = TPTextAccessoryConfig.valueText(AppConfig.recordNumber)
        valueConfig.valueMargins = UIEdgeInsets(right: 16.0)
        cellItem.valueConfig = valueConfig
        cellItem.didSelectHandler = { [weak self] in
            self?.clickRecordNumber()
        }
        return cellItem
    }()
    
    // MARK: - Section
    lazy var versionSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [versionCellItem]
        return sectionController
    }()
    
    lazy var legalSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [termsCellItem, privacyCellItem]
        return sectionController
    }()
    
    lazy var recordNumberSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = normalHeaderHeight
        sectionController.cellItems = [recordNumberCellItem]
        return sectionController
    }()
    
    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("About")
        self.sectionControllers = [versionSectionController,
                                   legalSectionController,
                                   recordNumberSectionController]
        self.reloadData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateHeaderViewLayout()
    }
    
    /// 更新表头布局（作为列表头部视图，宽度变化后需要重新设置）
    private func updateHeaderViewLayout() {
        let width = tableView.width
        guard width > 0 else {
            return
        }
        
        let size = CGSize(width: width, height: AppSettingAboutHeaderView.preferredHeight)
        guard headerViewSize != size else {
            return
        }
        
        headerViewSize = size
        headerView.frame = CGRect(origin: .zero, size: size)
        tableView.tableHeaderView = headerView
    }
    
    // MARK: - 事件
    private func clickTerms() {
        AppLinkUtil.openTerms()
    }
    
    private func clickPrivacy() {
        AppLinkUtil.openPrivacyPolicy()
    }
    
    private func clickRecordNumber() {
        AppLinkUtil.openRecordNumber()
    }
    
}

/// 关于页表头视图：居中显示应用图标
class AppSettingAboutHeaderView: UIView {
    
    /// 表头高度
    static let preferredHeight: CGFloat = 140.0
    
    /// 图标尺寸
    private let logoSize = CGSize(width: 84.0, height: 84.0)
    
    /// 图标名称
    var imageName: String? {
        didSet {
            logoImageView.image = imageName.flatMap { resGetImage($0) }
        }
    }
    
    /// 图标视图
    private lazy var logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupSubviews() {
        self.backgroundColor = .clear
        addSubview(logoImageView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        logoImageView.size = logoSize
        logoImageView.centerX = width / 2.0
        logoImageView.centerY = height / 2.0
    }
}
