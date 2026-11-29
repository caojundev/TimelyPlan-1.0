//
//  WSFocusSystemTimerColumnView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/24.
//

import Foundation
import UIKit

// MARK: - 列视图

/// 系统计时器列视图。
///
/// 展示单个默认计时器：上方图标，中间名称与描述，底部开始专注按钮。
/// 整列与开始按钮响应同一点击；尺寸由外部决定。
class WSFocusSystemTimerColumnView: WSColumnIconInfoView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 开始按钮尺寸
        static let startButtonSize = CGSize(width: 36.0, height: 36.0)
        
        /// 按钮命中区域外扩
        static let startButtonHitMargin: CGFloat = 8.0
    }
    
    /// 当前展示的计时器
    private(set) var timer: FocusSystemTimer?
    
    /// 点击开始按钮回调
    var didClickStartHandler: (() -> Void)?
    
    /// 点击列的点击手势
    private lazy var tapGesture: UITapGestureRecognizer = {
        return UITapGestureRecognizer(target: self, action: #selector(clickColumn(_:)))
    }()
    
    /// 开始专注按钮
    private lazy var startButton: TPImageButton = {
        let button = TPImageButton()
        button.normalImage = resGetImage("timer_start_24")
        button.padding = .zero
        button.normalImageColor = .primary
        button.normalBackgroundColor = .primary.withAlphaComponent(0.15)
        button.selectedBackgroundColor = .primary.withAlphaComponent(0.25)
        button.cornerRadius = .greatestFiniteMagnitude
        button.hitTestEdgeInsets = UIEdgeInsets(value: -Metrics.startButtonHitMargin)
        button.addTarget(self, action: #selector(clickStartButton(_:)), for: .touchUpInside)
        return button
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        iconWidthRatio = 0.36
        iconMinSide = 24.0
        iconMaxSide = 40.0
        
        accessoryView = startButton
        accessorySize = Metrics.startButtonSize
        
        /// 整列与开始按钮响应同一点击
        tapGesture.delegate = self
        addGestureRecognizer(tapGesture)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 交互
    @objc private func clickStartButton(_ sender: TPImageButton) {
        didClickStartHandler?()
    }
    
    /// 点击列：与点击列内开始按钮效果一致
    @objc private func clickColumn(_ gesture: UITapGestureRecognizer) {
        guard timer != nil else {
            return
        }
        
        TPImpactFeedback.impactWithSoftStyle()
        didClickStartHandler?()
    }
    
    // MARK: - 渲染
    /// 更新展示的计时器。传 nil 时清空内容
    func update(with timer: FocusSystemTimer?) {
        self.timer = timer
        
        guard let timer = timer else {
            update(icon: nil,
                   iconForeColor: nil,
                   iconBackColor: .clear,
                   title: nil,
                   subtitle: nil)
            updateStartButtonColor(with: .primary)
            return
        }
        
        update(icon: timer.timerType.iconName.map { TPIcon(name: $0) },
               iconForeColor: timer.timerColor,
               iconBackColor: timer.timerColor.withAlphaComponent(0.15),
               title: timer.timerType.title,
               subtitle: timer.briefInfo)
        updateStartButtonColor(with: timer.timerColor)
    }
    
    /// 按钮颜色跟随计时器颜色
    private func updateStartButtonColor(with color: UIColor) {
        startButton.normalImageColor = color
        startButton.normalBackgroundColor = color.withAlphaComponent(0.15)
        startButton.selectedBackgroundColor = color.withAlphaComponent(0.25)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension WSFocusSystemTimerColumnView: UIGestureRecognizerDelegate {
    
    /// 开始按钮自行处理点击，避免同时触发列点击
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else {
            return true
        }
        
        return !touchedView.isDescendant(of: startButton)
    }
}
