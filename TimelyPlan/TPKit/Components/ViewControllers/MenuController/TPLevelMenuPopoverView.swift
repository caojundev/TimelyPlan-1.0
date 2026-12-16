//
//  TPLevelMenuPopoverView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/4/3.
//

import Foundation
import UIKit

class TPLevelMenuPopoverView: TPBasePopoverView {
    
    /// 菜单宽度
    var menuContentWidth: CGFloat = 240.0
    
    /// 菜单内容最大高度
    private let minMenuContentHeight: CGFloat = 50.0
    private let maxMenuContentHeight: CGFloat = 600.0
    
    private let listView = TPMenuListView()
    
    /// 上级菜单视图（根菜单为 nil）
    private(set) weak var parentMenuView: TPLevelMenuPopoverView?
    
    /// 上级菜单中展开本菜单的菜单动作
    private(set) var parentMenuAction: TPMenuAction?
    
    /// 子菜单视图（未展开时为 nil）
    private(set) var subMenuView: TPLevelMenuPopoverView?
    
    /// 根菜单视图
    var rootMenuView: TPLevelMenuPopoverView {
        return parentMenuView?.rootMenuView ?? self
    }
    
    /// 子菜单展开时本层菜单宽度缩小长度（单位 pt）
    var subMenuShrinkInset: CGFloat = 8.0
    
    /// 子菜单展开时的缩放比例：按宽度缩小 subMenuShrinkInset 计算
    private var subMenuScale: CGFloat {
        let width = self.bounds.width > 0 ? self.bounds.width : menuContentWidth
        guard width > 0 else {
            return 1.0
        }
        
        return (width - subMenuShrinkInset) / width
    }
    
    init(menuItems: [TPMenuItem]) {
        super.init(frame: .zero)
        self.contentView.backgroundColor = .secondarySystemGroupedBackground
        self.preferredPosition = .bottomLeft
        self.permittedPositions = [.bottomLeft,
                                   .bottomRight,
                                   .topLeft,
                                   .topRight]
        self.listView.menuItems = menuItems
        self.listView.didSelectMenuAction = { [weak self] action in
            self?.selectMenuAction(action)
        }
        
        self.listView.reloadData()
    }
    
    convenience init?(action: TPMenuAction) {
        guard let subMenuItems = action.subMenuItems, subMenuItems.count > 0 else {
            return nil
        }
        
        self.init(menuItems: subMenuItems)
        self.parentMenuAction = action
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func setupSubviews() {
        super.setupSubviews()
        self.popoverView = listView
    }
    
    override var popoverContentSize: CGSize {
        var contentSize = listView.contentSize
        contentSize.width = menuContentWidth
        contentSize.height = clampedValue(contentSize.height,
                                          minMenuContentHeight,
                                          maxMenuContentHeight)
        return contentSize
    }
    
    // MARK: - 选中菜单项
    func selectMenuAction(_ action: TPMenuAction) {
        /// 本层已展开子菜单：本次点击只关闭全部子菜单，本层菜单不响应点击
        guard subMenuView == nil else {
            closeSubMenus()
            return
        }
        
        guard action.hasSubMenu else {
            /// 无子菜单：关闭整组菜单（根菜单隐藏时会递归关闭所有子菜单）
            let rootMenuView = self.rootMenuView
            if action.handleBeforeDismiss {
                action.handler?(action)
                rootMenuView.hide(animated: isHideWithAnimation)
            } else {
                rootMenuView.hide(animated: isHideWithAnimation) {
                    action.handler?(action)
                }
            }

            return
        }

        /// 显示子菜单
        showSubMenu(for: action)
    }
    
    private func showSubMenu(for action: TPMenuAction) {
        guard let menuView = TPLevelMenuPopoverView(action: action),
              let sourceView = listView.sourceView(for: action) else {
            return
        }

        menuView.parentMenuView = self
        self.subMenuView = menuView
        /// 子菜单展示期间本层菜单不响应点击
        self.listView.isUserInteractionEnabled = false
        /// 子菜单弹出时缩小本层菜单
        self.setContentScale(subMenuScale, animated: true)
        menuView.menuContentWidth = menuContentWidth
        menuView.show(from: sourceView,
                      sourceRect: sourceView.bounds,
                      isCovered: false,
                      preferredPosition: preferredPosition,
                      permittedPositions: permittedPositions,
                      animated: true)
    }
    
    // MARK: - 隐藏菜单
    override func hide(animated: Bool, completion: (() -> Void)? = nil) {
        /// 递归关闭所有子菜单：每层只负责自己的直接子菜单
        subMenuView?.hide(animated: animated)
        subMenuView = nil
        super.hide(animated: animated, completion: completion)
    }
    
    // MARK: - 点击处理
    /// 命中测试只做判断，不能修改任何状态（UIKit 可能对同一次触摸多次调用 hitTest）：
    /// 1. 点击在本层菜单外且本层不是根菜单：不认领，交给更底层的菜单视图判断；
    /// 2. 点击在本层菜单内且本层无子菜单：正常命中列表；
    /// 3. 其它情况（菜单外由根菜单收口 / 本层已展开子菜单）：由本层认领，不下发给列表。
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let isInside = self.bounds.contains(point)
        if isInside, subMenuView == nil {
            return super.hitTest(point, with: event)
        }

        guard isInside || parentMenuView == nil else {
            return nil
        }

        return self
    }

    // MARK: - 触摸结束
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)

        let isInside = touches.first.map { self.bounds.contains($0.location(in: self)) } ?? false

        /// 点击在所有菜单区域外：由根菜单关闭整组菜单
        if !isInside {
            guard parentMenuView == nil else {
                return
            }

            hide(animated: isHideWithAnimation)
            return
        }

        /// 点击在本层菜单内且已展开子菜单：这次点击只关闭全部子菜单，本层菜单不响应点击
        if subMenuView != nil {
            closeSubMenus()
        }
    }

    /// 关闭本层所有子菜单（子菜单隐藏时会递归关闭更深层级）
    private func closeSubMenus() {
        guard subMenuView != nil else {
            return
        }

        subMenuView?.hide(animated: isHideWithAnimation)
        subMenuView = nil
        self.listView.isUserInteractionEnabled = true
        /// 子菜单关闭后恢复本层菜单大小
        self.setContentScale(1.0, animated: isHideWithAnimation)
    }
    
}
