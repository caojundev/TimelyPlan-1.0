//
//  GoalReviewStatePickerView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/20.
//

import Foundation
import UIKit

/// 五点状态选择视图：1...5 分，选中第 N 个则前 N 个圆点全部填充，并使用第 N 档颜色。
final class GoalReviewStatePickerView: UIView {

    private enum Metrics {
        static let count = 5
        static let dot: CGFloat = 18
        static let height: CGFloat = 44
        static let gap: CGFloat = 4 // 圆点外圈留白，用于压住轨道
    }

    // MARK: - 公开属性

    private(set) var value: Int = 3

    /// 仅用户点击 / 拖动 / 无障碍调整时回调，代码调用 setValue 不会触发
    var onChange: ((Int) -> Void)?

    /// 圆点间隙 / 轨道的底色，需与所在面板背景一致
    var gapColor: UIColor = UIColor(hex: 0x15151B) {
        didSet {
            setNeedsLayout()
            apply(animated: false)
        }
    }

    // MARK: - 图层

    private let trackLayer = CALayer()
    private var gapLayers: [CALayer] = []
    private var dotLayers: [CALayer] = []
    private var ringLayers: [CALayer] = []

    /// 轨道连接线颜色（浅色使用深色半透明，深色使用白色半透明）
    private let trackColor = Color(light: 0x000000, 0.10, dark: 0xffffff, 0.08)

    /// 未填充圆点填充色（浅色显示浅灰色，深色显示深灰色）
    private let inactiveFill = Color(light: 0xE5E6EB, dark: 0x23232D)

    /// 未填充圆点边框色
    private let inactiveBorder = Color(light: 0x000000, 0.12, dark: 0xffffff, 0.13)

    // MARK: - 初始化

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    convenience init() {
        self.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .clear
        isOpaque = false
        isAccessibilityElement = true
        accessibilityLabel = "状态"
        accessibilityTraits = [.adjustable]
        buildLayers()
        apply(animated: false)
        updateAccessibility()
    }

    private func buildLayers() {
        trackLayer.cornerRadius = 1
        layer.addSublayer(trackLayer)

        for _ in 0..<Metrics.count {
            let gap = CALayer()
            let dot = CALayer()
            let ring = CALayer()
            dot.masksToBounds = false
            ring.backgroundColor = UIColor.clear.cgColor
            ring.borderWidth = 1.5
            layer.addSublayer(gap)
            layer.addSublayer(dot)
            layer.addSublayer(ring)
            gapLayers.append(gap)
            dotLayers.append(dot)
            ringLayers.append(ring)
        }
        updateAppearance()
    }

    /// 按当前样式解析颜色，适配浅色 / 深色模式切换
    private func resolvedCGColor(_ color: UIColor) -> CGColor {
        return color.resolvedColor(with: traitCollection).cgColor
    }

    /// 更新轨道与未填充圆点边框颜色
    private func updateAppearance() {
        trackLayer.backgroundColor = resolvedCGColor(trackColor)
        let borderColor = resolvedCGColor(inactiveBorder)
        for ring in ringLayers {
            ring.borderColor = borderColor
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateAppearance()
        apply(animated: false)
        setNeedsLayout()
    }

    // MARK: - 布局（纯 frame）

    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: Metrics.height)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        return CGSize(width: size.width, height: Metrics.height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.height > 0 else { return }
        let count = Metrics.count
        let dot = Metrics.dot
        let cell = bounds.width / CGFloat(count)
        let centerY = bounds.midY
        let firstX = cell * 0.5
        let lastX = bounds.width - cell * 0.5

        trackLayer.frame = CGRect(x: firstX, y: centerY - 1,
                                  width: max(0, lastX - firstX), height: 2)

        updateAppearance()
        let gapCGColor = resolvedCGColor(gapColor)
        let gapSize = dot + Metrics.gap * 2
        for i in 0..<count {
            let center = CGPoint(x: cell * (CGFloat(i) + 0.5), y: centerY)

            let gap = gapLayers[i]
            gap.backgroundColor = gapCGColor
            gap.bounds = CGRect(x: 0, y: 0, width: gapSize, height: gapSize)
            gap.cornerRadius = gapSize / 2
            gap.position = center

            layoutDot(at: i, center: center)

            let ringSize = gapSize + 6
            let ring = ringLayers[i]
            ring.bounds = CGRect(x: 0, y: 0, width: ringSize, height: ringSize)
            ring.cornerRadius = ringSize / 2
            ring.position = center
        }
    }

    private func layoutDot(at index: Int, center: CGPoint) {
        let dot = dotLayers[index]
        dot.bounds = CGRect(x: 0, y: 0, width: Metrics.dot, height: Metrics.dot)
        dot.cornerRadius = Metrics.dot / 2
        dot.position = center
        dot.shadowPath = UIBezierPath(ovalIn: dot.bounds).cgPath
    }

    // MARK: - 数据与外观

    /// 代码设置状态：animated 控制过渡，notify 为 true 才会触发 onChange
    func setValue(_ newValue: Int, animated: Bool = true, notify: Bool = false) {
        let clamped = min(max(newValue, 1), Metrics.count)
        guard clamped != value else { return }
        value = clamped
        apply(animated: animated)
        updateAccessibility()
        if notify { onChange?(clamped) }
    }

    private func apply(animated: Bool) {
        let color = GoalReviewStateLevel.colors[value - 1]

        let changes = {
            for i in 0..<Metrics.count {
                let filled = i < self.value
                let isCurrent = i == self.value - 1
                let dot = self.dotLayers[i]

                dot.backgroundColor = (filled ? color : self.inactiveFill).resolvedColor(with: self.traitCollection).cgColor
                dot.borderWidth = filled ? 0 : 1.5
                dot.borderColor = self.resolvedCGColor(self.inactiveBorder)
                dot.shadowColor = color.cgColor
                dot.shadowOpacity = filled ? 0.6 : 0
                dot.shadowRadius = 5
                dot.shadowOffset = .zero
                dot.transform = CATransform3DMakeScale(isCurrent ? 1.14 : 1, isCurrent ? 1.14 : 1, 1)
                self.ringLayers[i].isHidden = !isCurrent
            }
        }

        CATransaction.begin()
        CATransaction.setDisableActions(!animated)
        if animated {
            CATransaction.setAnimationDuration(0.2)
            CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeOut))
        }
        changes()
        CATransaction.commit()
    }

    private func updateAccessibility() {
        let name = resGetString(GoalReviewStateLevel.names[value - 1])
        accessibilityValue = "\(value) / 5，\(name)"
    }

    // MARK: - 交互

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        select(at: touch.location(in: self), feedback: true)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        select(at: touch.location(in: self), feedback: true)
    }

    private func select(at point: CGPoint, feedback: Bool) {
        let cell = bounds.width / CGFloat(Metrics.count)
        guard cell > 0 else { return }
        let index = min(max(Int(point.x / cell), 0), Metrics.count - 1)
        let newValue = index + 1
        guard newValue != value else { return }
        setValue(newValue, animated: true, notify: true)
        if feedback {
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    override func accessibilityIncrement() {
        guard value < Metrics.count else { return }
        setValue(value + 1, animated: true, notify: true)
        UISelectionFeedbackGenerator().selectionChanged()
    }

    override func accessibilityDecrement() {
        guard value > 1 else { return }
        setValue(value - 1, animated: true, notify: true)
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
