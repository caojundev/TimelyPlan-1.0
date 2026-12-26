//
//  GoalReviewStateIndicatorView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/20.
//

import Foundation
import UIKit

/// 复盘状态色阶
enum GoalReviewStateLevel {
    /// 1...5 对应的填充色：红 / 橙 / 琥珀 / 紫 / 绿（加深饱和度，提升小圆点可辨识度）
    static let colors: [UIColor] = [
        UIColor(hex: 0xDC2626),
        UIColor(hex: 0xEA580C),
        UIColor(hex: 0xD97706),
        UIColor(hex: 0x7C3AED),
        UIColor(hex: 0x16A34A)
    ]
    
    static let names = ["Low", "Below Average", "Steady", "Good", "High"]
}

/// 复盘状态紧凑指示视图：仅显示 5 个小圆点，前 value 个按当前档位颜色填充
final class GoalReviewStateIndicatorView: UIView {

    private enum Metrics {
        static let count = 5
        static let dot: CGFloat = 7
        static let gap: CGFloat = 4
        static let height: CGFloat = 18
    }

    /// 未高亮圆点颜色（浅色模式使用深色半透明，深色模式使用白色半透明）
    private let inactiveColor = Color(light: 0x000000, 0.12, dark: 0xffffff, 0.15)
    private var dotViews: [UIView] = []

    /// 状态值（1...5）
    var value: Int = 3 {
        didSet {
            updateDots()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .clear
        isOpaque = false
        for _ in 0..<Metrics.count {
            let dot = UIView()
            dot.isUserInteractionEnabled = false
            dot.layer.cornerRadius = Metrics.dot / 2
            addSubview(dot)
            dotViews.append(dot)
        }
        updateDots()
    }

    override var intrinsicContentSize: CGSize {
        let width = CGFloat(Metrics.count) * Metrics.dot
            + CGFloat(Metrics.count - 1) * Metrics.gap
        return CGSize(width: width, height: Metrics.height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let totalWidth = CGFloat(Metrics.count) * Metrics.dot
            + CGFloat(Metrics.count - 1) * Metrics.gap
        var x = max(0.0, (bounds.width - totalWidth) / 2.0)
        let y = (bounds.height - Metrics.dot) / 2.0
        for dot in dotViews {
            dot.frame = CGRect(x: x, y: y, width: Metrics.dot, height: Metrics.dot)
            x += Metrics.dot + Metrics.gap
        }
    }

    private func updateDots() {
        let level = min(max(value, 1), Metrics.count)
        let color = GoalReviewStateLevel.colors[level - 1]
        for (index, dot) in dotViews.enumerated() {
            dot.backgroundColor = index < level ? color : inactiveColor
        }
    }
}
