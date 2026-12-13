//
//  CountdownDisplayModeMenuController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/9/25.
//

import Foundation
import UIKit

/// 倒数日显示方式菜单管理类
///
/// 封装“预设显示方式 + 自定义提前天数”的菜单选择逻辑：
/// 由外部传入当前显示方式，用户在菜单中选中后通过 `didSelectDisplayMode` 回调返回结果。
final class CountdownDisplayModeMenuController: TPMenuListViewController {
    
    /// 菜单内容宽度
    static let contentWidth = 180.0
    
    /// 当前显示方式（用于勾选与自定义天数回显）
    private let currentDisplayMode: CountdownDisplayMode
    
    /// 选中显示方式回调
    var didSelectDisplayMode: ((CountdownDisplayMode) -> Void)?
    
    // MARK: - 初始化
    /// - Parameter currentDisplayMode: 当前显示方式
    init(currentDisplayMode: CountdownDisplayMode) {
        self.currentDisplayMode = currentDisplayMode
        super.init(nibName: nil, bundle: nil)
        menuContentWidth = Self.contentWidth
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        menuItems = [displayModeMenuItem()]
        reloadData()
    }
    
    // MARK: - 显示菜单
    /// 从指定视图弹出显示方式菜单
    /// - Parameters:
    ///   - sourceView: 菜单锚点视图
    ///   - sourceRect: 锚点区域，默认取 `sourceView.bounds`
    ///   - isSourceViewCovered: 锚点视图是否被菜单遮挡
    ///   - preferredPosition: 首选弹出位置
    ///   - permittedPositions: 允许的弹出位置
    func show(from sourceView: UIView,
              sourceRect: CGRect? = nil,
              isSourceViewCovered: Bool = false,
              preferredPosition: TPPopoverPosition = .bottomLeft,
              permittedPositions: [TPPopoverPosition] = [.bottomLeft, .topLeft]) {
        popoverShow(from: sourceView,
                    sourceRect: sourceRect ?? sourceView.bounds,
                    isSourceViewCovered: isSourceViewCovered,
                    preferredPosition: preferredPosition,
                    permittedPositions: permittedPositions)
    }
    
    // MARK: - 菜单条目
    /// 显示方式菜单条目（预设模式 + 自定义提前天数）
    private func displayModeMenuItem() -> TPMenuItem {
        return CountdownDisplayMode.menuItem(with: currentDisplayMode) { [weak self] mode in
            self?.didSelectDisplayMode?(mode)
        }
    }
}

// MARK: - 显示方式菜单条目
extension CountdownDisplayMode {
    
    /// 构建显示方式菜单条目（预设显示方式 + 自定义提前天数）
    /// - Parameters:
    ///   - currentMode: 当前显示方式（用于勾选与自定义天数回显）
    ///   - didSelect: 选中显示方式回调
    static func menuItem(with currentMode: CountdownDisplayMode,
                         didSelect: @escaping (CountdownDisplayMode) -> Void) -> TPMenuItem {
        var actions = presetModes.map { preset -> TPMenuAction in
            let action = TPMenuAction()
            action.title = preset.title
            action.handleBeforeDismiss = true
            action.isChecked = preset == currentMode
            action.handler = { _ in
                didSelect(preset)
            }
            
            return action
        }
        
        // 自定义提前天数：当前天数不属于预设模式时展示具体天数并选中
        let isCustomAdvanceDays = !presetModes.contains(currentMode)
        let customAction = TPMenuAction()
        customAction.title = resGetString("Custom")
        customAction.subtitle = isCustomAdvanceDays ? currentMode.title : nil
        customAction.isChecked = isCustomAdvanceDays
        customAction.handler = { _ in
            showAdvanceDaysPicker(currentMode: currentMode, didSelect: didSelect)
        }
        actions.append(customAction)
        
        let menuItem = TPMenuItem()
        menuItem.actions = actions
        return menuItem
    }
    
    // MARK: - 自定义提前天数
    /// 编辑自定义提前天数（1...99）
    /// - Parameters:
    ///   - currentMode: 当前显示方式（用于回显已选天数）
    ///   - didSelect: 选中显示方式回调
    private static func showAdvanceDaysPicker(currentMode: CountdownDisplayMode,
                                              didSelect: @escaping (CountdownDisplayMode) -> Void) {
        let pickerVC = TPCountPickerViewController()
        pickerVC.minimumCount = daysRange.lowerBound
        pickerVC.maximumCount = daysRange.upperBound
        pickerVC.count = validDays(currentMode.advanceDays ?? pickerVC.minimumCount)
        pickerVC.tailingTextForCount = { _ in
            return resGetString("Days")
        }
        
        pickerVC.didPickCount = { days in
            didSelect(.daysBefore(days))
        }
        
        pickerVC.popoverShow()
    }
}
