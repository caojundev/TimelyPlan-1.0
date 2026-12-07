//
//  WSFlipClockSmallDateContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation
import UIKit

// MARK: - 内容视图

/// 翻页时钟·小·日期的内容视图。
///
/// 顶部展示月份、底部展示周几，中间的方形翻页卡片展示当天日期。
class WSFlipClockSmallDateContentView: WSPluginContentView {

    /// 布局比例。均以组件短边为基准，避免固定尺寸在不同设备上错位。
    private enum Metrics {

        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 10.0)

        /// 月份字号占短边的比例
        static let monthFont: CGFloat = 0.08

        /// 周几字号占短边的比例
        static let weekdayFont: CGFloat = 0.08

        /// 标签与日期卡片的间距占短边的比例
        static let cardSpacing: CGFloat = 0.04

        /// 日期数字字号占卡片边长的比例
        static let dayFont: CGFloat = 0.86

        /// 卡片圆角半径占卡片边长的比例
        static let cardCorner: CGFloat = 0.16

        /// 卡片中线空白占卡片边长的比例
        static let cardSeparatorSpacing: CGFloat = 0.06

        /// 卡片中线高度占卡片边长的比例
        static let cardSeparatorHeight: CGFloat = 0.025

        /// 卡片阴影半径占卡片边长的比例
        static let cardShadow: CGFloat = 0.06
    }

    /// 顶部月份标签
    private let monthLabel = UILabel()

    /// 底部周几标签
    private let weekdayLabel = UILabel()

    /// 中间日期卡片
    private let dateCardView = FlipClockCardView()

    /// 当前展示的日期。日期未变化时跳过刷新，避免重复触发翻页动画
    private var currentDate: Date?

    /// 已应用字号的组件短边
    private var appliedUnit: CGFloat = 0.0

    /// 已应用样式的卡片边长
    private var appliedCardSide: CGFloat = 0.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        padding = Metrics.padding

        for label in [monthLabel, weekdayLabel] {
            label.textAlignment = .center
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.6
            addSubview(label)
        }

        monthLabel.textColor = .label
        weekdayLabel.textColor = .secondaryLabel

        /// 深浅色模式下卡片都保持翻页时钟的深色外观
        dateCardView.backColor = Color(light: 0x232323, dark: 0x3A3A3C)
        dateCardView.textColor = Color(light: 0xFFFFFF, 0.92, dark: 0xFFFFFF, 0.92)
        dateCardView.separatorLineColor = Color(light: 0x232323, dark: 0x3A3A3C)
        dateCardView.shadowColor = Color(light: 0x000000, 0.18, dark: 0x000000, 0.4)
        dateCardView.setText("0", animated: false)
        addSubview(dateCardView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 布局
    override func layoutSubviews() {
        super.layoutSubviews()

        let contentFrame = layoutFrame()
        guard contentFrame.width > 0.0, contentFrame.height > 0.0 else {
            return
        }

        if currentDate == nil {
            refreshDate(Date(), animated: false)
        }

        let unit = min(contentFrame.width, contentFrame.height)
        applyFontsIfNeeded(for: unit)

        let spacing = unit * Metrics.cardSpacing
        let monthHeight = ceil(monthLabel.font.lineHeight)
        let weekdayHeight = ceil(weekdayLabel.font.lineHeight)

        monthLabel.frame = CGRect(x: contentFrame.minX,
                                  y: contentFrame.minY,
                                  width: contentFrame.width,
                                  height: monthHeight)
        weekdayLabel.frame = CGRect(x: contentFrame.minX,
                                    y: contentFrame.maxY - weekdayHeight,
                                    width: contentFrame.width,
                                    height: weekdayHeight)

        /// 中间区域放置方形卡片，边长取可用宽度与剩余高度的较小值
        let cardAreaTop = monthLabel.frame.maxY + spacing
        let cardAreaBottom = weekdayLabel.frame.minY - spacing
        let cardAreaHeight = max(cardAreaBottom - cardAreaTop, 0.0)
        let cardSide = max(min(contentFrame.width, cardAreaHeight), 0.0)

        dateCardView.frame = CGRect(x: contentFrame.midX - cardSide / 2.0,
                                    y: cardAreaTop + (cardAreaHeight - cardSide) / 2.0,
                                    width: cardSide,
                                    height: cardSide)

        applyCardStyleIfNeeded(for: cardSide)
    }

    /// 按组件短边更新字号。短边未变化时跳过，避免每次布局重复设置字体
    private func applyFontsIfNeeded(for unit: CGFloat) {
        guard appliedUnit != unit else {
            return
        }

        appliedUnit = unit
        monthLabel.font = .systemFont(ofSize: max(floor(unit * Metrics.monthFont), 1.0), weight: .semibold)
        weekdayLabel.font = .systemFont(ofSize: max(floor(unit * Metrics.weekdayFont), 1.0), weight: .medium)
    }

    /// 按卡片边长更新卡片样式。边长未变化时跳过
    private func applyCardStyleIfNeeded(for side: CGFloat) {
        guard appliedCardSide != side else {
            return
        }

        appliedCardSide = side
        dateCardView.cornerRadius = side * Metrics.cardCorner
        dateCardView.font = .robotoMonoBoldFont(size: max(floor(side * Metrics.dayFont), 1.0))
        dateCardView.separatorSpacing = side * Metrics.cardSeparatorSpacing
        dateCardView.separatorLineHeight = max(floor(side * Metrics.cardSeparatorHeight), 1.0)
        dateCardView.shadowRadius = side * Metrics.cardShadow
        dateCardView.setNeedsLayout()
    }

    // MARK: - 渲染
    override func update(with dataItem: WSPluginDataItem?) {
        super.update(with: dataItem)
        refreshDate(.now, animated: true)
    }

    // MARK: - 日期
    /// 按数据条目中的日期刷新文本。日期未变化时不做处理
    private func refreshDate(_ date: Date, animated: Bool) {
        let currentDate = currentDate ?? .distantPast
        guard !currentDate.isInSameDayAs(date) else {
            return
        }
        
        self.currentDate = date
        monthLabel.text = Date.monthSymbol(ofMonth: date.month)
        weekdayLabel.text = date.weekdaySymbol()
        dateCardView.setText("\(date.day)", animated: animated)
    }
}
