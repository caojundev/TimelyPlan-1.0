//
//  CountdownEventMenu.swift
//  TimelyPlan
//
//  Created by caojun on 2026/9/14.
//

import Foundation
import UIKit

/// 倒数日事项操作菜单
enum CountdownEventMenuType: String, TPMenuRepresentable {
    case myDay        /// 在我的一天中显示
    case calendar     /// 在日历中显示
    case edit         /// 编辑
    case archive      /// 归档
    case unarchive    /// 取消归档
    case delete       /// 删除
    
    var title: String {
        switch self {
        case .myDay:
            return resGetString("My Day")
        case .calendar:
            return resGetString("Calendar")
        case .edit:
            return resGetString("Edit")
        case .archive:
            return resGetString("Archive")
        case .unarchive:
            return resGetString("Unarchive")
        case .delete:
            return resGetString("Delete")
        }
    }
    
    var iconName: String? {
        switch self {
        case .delete:
            return "shred_24"
        default:
            return rawValue + "_24"
        }
    }
    
    var actionStyle: TPMenuActionStyle {
        if self == .delete {
            return .destructive
        }
        
        return .normal
    }
}

class CountdownEventMenuController: TPBaseMenuController<CountdownEventMenuType> {
    
    /// 菜单内容宽度
    static let contentWidth: CGFloat = 240.0
    
        private let displayActionHeight = 60.0
    
    /// 菜单作用的倒数日事项
    let event: CountdownEvent
    
    /// 菜单操作处理器
    private let menuProcessor = CountdownEventMenuProcessor()
    
    init(event: CountdownEvent) {
        self.event = event
        super.init()
        menuContentWidth = Self.contentWidth
    }
    
    override func orderedMenuActionTypeLists() -> [Array<CountdownEventMenuType>] {
        return [ [.myDay],
                 [.calendar],
                 [.edit, .archive, .unarchive],
                 [.delete]]
    }
    
    override func menuActionTypes() -> [CountdownEventMenuType] {
        var types: [CountdownEventMenuType] = [.delete, .myDay, .calendar]
        if event.isArchived {
            /// 取消归档
            types.append(.unarchive)
        } else {
            types.append(.edit)
            types.append(.archive)
        }
        
        return types
    }
    
    override func updateMenuAction(_ action: TPMenuAction, for type: CountdownEventMenuType) {
        super.updateMenuAction(action, for: type)
        
        switch type {
        case .myDay:
            updateDisplayModeAction(action, type: .myDay, mode: event.myDayDisplayMode)
        case .calendar:
            updateDisplayModeAction(action, type: .calendar, mode: event.calendarDisplayMode)
        default:
            break
        }
    }
    
    /// 显示方式菜单动作：副标题展示当前的显示方式，并挂载显示方式子菜单
    private func updateDisplayModeAction(_ action: TPMenuAction,
                                         type: CountdownEventMenuType,
                                         mode: CountdownDisplayMode) {
        action.subtitle = mode.title
        action.height = displayActionHeight
        
        /// 此处需强引用：菜单控制器仅为局部对象，由菜单条目的回调持有才能存活
        let subMenuItem = CountdownDisplayMode.menuItem(with: mode) { displayMode in
            self.menuProcessor.performDisplayModeAction(type, mode: displayMode, for: self.event)
        }
        
        action.subMenuItems = [subMenuItem]
    }
    
    // MARK: - 显示菜单
    /// 使用多层级菜单控制器展示菜单
    override func showMenu(from sourceView: UIView,
                           sourceRect: CGRect? = nil,
                           isCovered: Bool = true) {
        let menuItems = menuItems()
        if menuItems.count == 0 {
            return
        }
        
        let menuViewController = TPLevelMenuViewController(menuItems: menuItems)
        menuViewController.menuContentWidth = menuContentWidth
        menuViewController.permittedPositions = permittedPositions
        
        /// 此处需强引用：菜单控制器仅为局部对象，由菜单的回调持有才能在菜单展示期间存活
        menuViewController.didSelectMenuAction = { action in
            guard let actionType = CountdownEventMenuType(rawValue: action.identifier) else {
                return
            }
            
            self.didSelectMenuActionType?(actionType)
        }
        
        menuViewController.show(from: sourceView,
                                sourceRect: sourceRect,
                                isCovered: isCovered)
    }
}

class CountdownEventMenuProcessor {
    
    func performMenuAction(_ type: CountdownEventMenuType, for event: CountdownEvent) {
        switch type {
        case .edit:
            CountdownPresenter.editEvent(event)
        case .archive:
            CountdownRepository.archiveEvent(event)
        case .unarchive:
            CountdownRepository.unarchiveEvent(event)
        case .delete:
            deleteEvent(event)
        case .myDay, .calendar:
            /// 显示方式由子菜单选择后通过 `performDisplayModeAction(_:mode:for:)` 处理
            break
        }
    }
    
    /// 执行显示方式操作（“我的一天” / “日历”）
    /// - Parameters:
    ///   - type: 菜单动作类型
    ///   - mode: 选中的显示方式
    ///   - event: 菜单作用的倒数日事项
    func performDisplayModeAction(_ type: CountdownEventMenuType,
                                  mode: CountdownDisplayMode,
                                  for event: CountdownEvent) {
        /// 使用最新内容更新，避免回写菜单展示期间的其它变更
        guard let latestEvent = CountdownRepository.getEvent(withIdentifier: event.identifier) else {
            return
        }
        
        switch type {
        case .myDay:
            CountdownRepository.updateEvent(latestEvent, myDayDisplayMode: mode)
        case .calendar:
            CountdownRepository.updateEvent(latestEvent, calendarDisplayMode: mode)
        default:
            break
        }
    }
    
    /// 弹窗确认删除事项
    func deleteEvent(_ event: CountdownEvent) {
        let deleteAction = TPAlertAction(type: .destructive,
                                         title: resGetString("Delete")) { action in
            CountdownRepository.deleteEvent(event)
        }
        
        let cancelAction = TPAlertAction(type: .cancel,
                                         title: resGetString("Cancel"))
        
        let format: String = resGetString("\"%@\" will be permanently deleted.")
        let message = String(format: format, event.displayName)
        let alertController = TPAlertController(title: resGetString("Delete Countdown"),
                                                message: message,
                                                actions: [cancelAction, deleteAction])
        alertController.show()
    }
}
