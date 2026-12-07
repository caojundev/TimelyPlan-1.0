//
//  WSFlipClockTimeView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation
import UIKit

// MARK: - 时间视图

/// 翻页时钟时间视图。
///
/// 左右各一张翻页卡片分别展示时与分，中间以冒号分隔；整体在视图内水平垂直居中。
class WSFlipClockTimeView: UIView {

    /// 布局比例。均以视图短边为基准，避免固定尺寸在不同设备上错位。
    private enum Metrics {

        /// 冒号区域宽度占短边的比例
        static let colonWidth: CGFloat = 0.12

        /// 卡片与冒号之间的间距占短边的比例
        static let cardSpacing: CGFloat = 0.05

        /// 时分数字字号占卡片边长的比例
        static let digitFont: CGFloat = 0.78

        /// 冒号字号占卡片边长的比例
        static let colonFont: CGFloat = 0.46

        /// 卡片圆角半径占卡片边长的比例
        static let cardCorner: CGFloat = 0.16

        /// 卡片中线空白占卡片边长的比例
        static let cardSeparatorSpacing: CGFloat = 0.06

        /// 卡片中线高度占卡片边长的比例
        static let cardSeparatorHeight: CGFloat = 0.025

        /// 卡片阴影半径占卡片边长的比例
        static let cardShadow: CGFloat = 0.06
    }

    /// 未设置时间时的占位内容
    private let placeholderText = "00"

    /// 小时卡片
    private let hourCardView = FlipClockCardView()

    /// 分钟卡片
    private let minuteCardView = FlipClockCardView()

    /// 中间的冒号标签
    private let colonLabel = UILabel()

    /// 当前展示的小时。未变化时跳过刷新，避免重复触发翻页动画
    private var currentHour: Int?

    /// 当前展示的分钟。未变化时跳过刷新，避免重复触发翻页动画
    private var currentMinute: Int?

    /// 已应用样式的卡片边长
    private var appliedCardSide: CGFloat = 0.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = false

        colonLabel.text = ":"
        colonLabel.textAlignment = .center
        colonLabel.textColor = .label
        colonLabel.adjustsFontSizeToFitWidth = true
        colonLabel.minimumScaleFactor = 0.6
        addSubview(colonLabel)

        /// 深浅色模式下卡片都保持翻页时钟的深色外观
        for cardView in [hourCardView, minuteCardView] {
            cardView.backColor = Color(light: 0x232323, dark: 0x3A3A3C)
            cardView.textColor = Color(light: 0xFFFFFF, 0.92, dark: 0xFFFFFF, 0.92)
            cardView.separatorLineColor = Color(light: 0x232323, dark: 0x3A3A3C)
            cardView.shadowColor = Color(light: 0x000000, 0.18, dark: 0x000000, 0.4)
            cardView.setText(placeholderText, animated: false)
            addSubview(cardView)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 布局
    override func layoutSubviews() {
        super.layoutSubviews()

        let contentFrame = bounds
        guard contentFrame.width > 0.0, contentFrame.height > 0.0 else {
            return
        }

        let unit = min(contentFrame.width, contentFrame.height)
        let colonWidth = unit * Metrics.colonWidth
        let spacing = unit * Metrics.cardSpacing

        /// 卡片为正方形，边长取可用高度与「去掉冒号与间距后的一半宽度」的较小值
        let cardAreaWidth = max(contentFrame.width - colonWidth - spacing * 2.0, 0.0)
        let cardSide = max(min(cardAreaWidth / 2.0, contentFrame.height), 0.0)

        /// 整体居中摆放
        let totalWidth = cardSide * 2.0 + spacing * 2.0 + colonWidth
        let left = contentFrame.minX + (contentFrame.width - totalWidth) / 2.0
        let top = contentFrame.minY + (contentFrame.height - cardSide) / 2.0

        hourCardView.frame = CGRect(x: left, y: top, width: cardSide, height: cardSide)
        colonLabel.frame = CGRect(x: hourCardView.right + spacing,
                                  y: contentFrame.minY,
                                  width: colonWidth,
                                  height: contentFrame.height)
        minuteCardView.frame = CGRect(x: colonLabel.right + spacing, y: top, width: cardSide, height: cardSide)

        applyCardStyleIfNeeded(for: cardSide)
    }

    /// 按卡片边长更新卡片与冒号的样式。边长未变化时跳过
    private func applyCardStyleIfNeeded(for side: CGFloat) {
        guard appliedCardSide != side else {
            return
        }

        appliedCardSide = side

        let font = UIFont.robotoMonoBoldFont(size: max(floor(side * Metrics.digitFont), 1.0))
        for cardView in [hourCardView, minuteCardView] {
            cardView.cornerRadius = side * Metrics.cardCorner
            cardView.font = font
            cardView.separatorSpacing = side * Metrics.cardSeparatorSpacing
            cardView.separatorLineHeight = max(floor(side * Metrics.cardSeparatorHeight), 1.0)
            cardView.shadowRadius = side * Metrics.cardShadow
            cardView.setNeedsLayout()
        }

        colonLabel.font = .systemFont(ofSize: max(floor(side * Metrics.colonFont), 1.0), weight: .bold)
    }

    // MARK: - 渲染
    /// 设置展示的时与分。仅刷新文本真正变化的卡片，避免内容未变时也触发翻页
    func setTime(hour: Int, minute: Int, animated: Bool) {
        if currentHour != hour {
            currentHour = hour
            hourCardView.setText(timeText(hour), animated: animated)
        }

        if currentMinute != minute {
            currentMinute = minute
            minuteCardView.setText(timeText(minute), animated: animated)
        }
    }

    // MARK: - 格式化
    /// 两位数字的时间文本
    private func timeText(_ value: Int) -> String {
        return String(format: "%02ld", value)
    }
}
