//
//  SideMenuViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2023/6/11.
//

import Foundation

protocol SideMenuViewControllerDelegate: AnyObject {

    /// 选中菜单回调
    func sideMenuViewController(_ vc: SideMenuViewController, didSelect menuType: SideMenuType)

    /// 隐藏侧边菜单栏
    func sideMenuViewControllerHideSideMenu(_ vc: SideMenuViewController)
    
}

class SideMenuViewController: TPTableViewController,
                                TPTableViewAdapterDataSource,
                                TPTableViewAdapterDelegate,
                                SettingAgentObserver {
    
    weak var delegate: SideMenuViewControllerDelegate?
    
    /// 当前选中菜单类型
    var selectedMenuType: SideMenuType = AppState.shared.validatedSideMenuType
    
    /// 侧边栏显示的菜单类型
    private(set) var displayedMenuTypes: [SideMenuType] = AppState.shared.displayedSideMenuTypes
    
    /// 侧边栏区块菜单
    private var menuItems: [TPMenuItem] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.showsVerticalScrollIndicator = false
        adapter.cellStyle.backgroundColor = resGetColor(.sidebar, .background)
        adapter.cellStyle.selectedBackgroundColor = resGetColor(.sidebar, .cell, .background, .selected)
        adapter.dataSource = self
        adapter.delegate = self
        AppState.shared.addObserver(self, forKey: .sideMenuTypeOrder)
        AppState.shared.addObserver(self, forKey: .hiddenSideMenuTypes)
        reloadMenus()
    }
    
    /// 重新加载侧边栏菜单
    func reloadMenus() {
        displayedMenuTypes = AppState.shared.displayedSideMenuTypes
        menuItems = SideMenuType.sideMenuItems(with: displayedMenuTypes)
        
        /// 当前选中菜单已被隐藏时，切换到第一个显示的菜单
        if !displayedMenuTypes.contains(selectedMenuType) {
            selectedMenuType = displayedMenuTypes.first ?? .myDay
        }
        
        adapter.reloadData()
        
        /// 菜单数量或顺序变化后，需要重新计算内容间距
        updateTableViewContentInset()
    }
    
    // MARK: - SettingAgentObserver
    func settingAgentDidChangeValue(for keyName: String) {
        if keyName == AppState.SettingKey.sideMenuTypeOrder.name ||
            keyName == AppState.SettingKey.hiddenSideMenuTypes.name {
            reloadMenus()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTableViewContentInset()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        /// 首次显示时列表内容尺寸才准确，此处再校准一次内容间距
        updateTableViewContentInset()
    }
    
    /// 更新列表内容间距（菜单内容较少时贴近底部显示）
    private func updateTableViewContentInset() {
        /// 列表尚未加入视图层级时强制布局会触发 UITableView 警告，且此时 contentSize 不准确，
        /// 因此延迟到列表加入窗口后的布局回调中处理
        guard tableView.window != nil else {
            return
        }
        
        /// 先确保列表按当前数据完成布局，否则 contentSize 为旧值会导致间距计算错误
        tableView.layoutIfNeeded()
        
        var inset = UIEdgeInsets.zero
        inset.top = max(view.safeHeight - tableView.contentSize.height, 0.0)
        guard tableView.contentInset != inset else {
            return
        }
        
        tableView.contentInset = inset
    }

    override func themeDidChange() {
        super.themeDidChange()
        tableView.backgroundColor = resGetColor(.sidebar, .background)
    }

    // MARK: - dataSource
    func sectionObjects(for adapter: TPTableViewAdapter) -> [ListDiffable]? {
        return menuItems
    }
    
    func adapter(_ adapter: TPTableViewAdapter, itemsForSectionObject sectionObject: ListDiffable) -> [ListDiffable]? {
        let menuItem = sectionObject as! TPMenuItem
        return menuItem.actions
    }
    
    // MARK: - Delegate
    func adapter(_ adapter: TPTableViewAdapter, classForCellAt indexPath: IndexPath) -> AnyClass? {
        return SideMenuCell.self
    }
    
    func adapter(_ adapter: TPTableViewAdapter, didDequeCell cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let cell = cell as! SideMenuCell
        cell.menuAction = adapter.item(at: indexPath) as? TPMenuAction
    }
    
    func adapter(_ adapter: TPTableViewAdapter, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60.0
    }

    func adapter(_ adapter: TPTableViewAdapter, heightForHeaderInSection section: Int) -> CGFloat {
        if section > 0 {
            return 3.0
        }
        
        return 0.0
    }
    
    func adapter(_ adapter: TPTableViewAdapter, classForHeaderInSection section: Int) -> AnyClass? {
        if section > 0 {
            return TPSeparatorTableHeaderFooterView.self
        }
        
        return nil
    }
    
    func adapter(_ adapter: TPTableViewAdapter, didDequeHeader headerView: UITableViewHeaderFooterView, inSection section: Int) {
        if let headerView = headerView as? TPSeparatorTableHeaderFooterView {
            headerView.lineColor = resGetColor(.sidebar, .separator)
        }
    }
    
    func adapter(_ adapter: TPTableViewAdapter, shouldShowCheckmarkForRowAt indexPath: IndexPath) -> Bool {
        guard let menuType = menuType(at: indexPath) else {
            return false
        }

        return menuType == selectedMenuType
    }
    
    func adapter(_ adapter: TPTableViewAdapter, didSelectRowAt indexPath: IndexPath) {
        guard let menuType = menuType(at: indexPath) else {
            return
        }
        
        if selectedMenuType != menuType {
            selectedMenuType = menuType
            delegate?.sideMenuViewController(self, didSelect: menuType)
            adapter.updateCheckmarks(animated: true)
        } else {
            /// 关闭侧边栏
            delegate?.sideMenuViewControllerHideSideMenu(self)
        }
    }
    
    // MARK: - 跳转
    /// 以代码方式选中菜单，与点击菜单走同一条回调链，同步勾选状态与当前页面
    func select(_ menuType: SideMenuType) {
        guard displayedMenuTypes.contains(menuType), selectedMenuType != menuType else {
            return
        }

        selectedMenuType = menuType
        delegate?.sideMenuViewController(self, didSelect: menuType)
        adapter.updateCheckmarks(animated: true)
    }

    func menuType(at indexPath: IndexPath) -> SideMenuType? {
        guard let menuAction = adapter.item(at: indexPath) as? TPMenuAction,
              let menuType = SideMenuType(rawValue: menuAction.identifier) else {
            return nil
        }
        
        return menuType
    }
    
}
