//
//  WSFlipClockMediumTimeContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation
import UIKit

// MARK: - 内容视图

/// 翻页时钟·中·时间的内容视图。
///
/// 顶部居中展示日期与周几，下方由时间视图展示时与分。
class WSFlipClockMediumTimeContentView: WSPluginContentView {

    /// 布局比例。均以组件短边为基准，避免固定尺寸在不同设备上错位。
    private enum Metrics {

        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 10.0)

        /// 日期字号占短边的比例
        static let dateFont: CGFloat = 0.09

        /// 日期标签与时间视图的间距占短边的比例
        static let dateSpacing: CGFloat = 0.06
    }

    /// 顶部日期标签。居中展示日期与周几
    private let dateLabel = UILabel()

    /// 时间视图。展示时与分
    private let timeView = WSFlipClockTimeView()

    /// 是否已展示过时间。首次展示直接落到最终画面，之后时分变化才翻页
    private var hasRenderedTime = false

    /// 已应用字号的组件短边
    private var appliedUnit: CGFloat = 0.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        padding = Metrics.padding

        dateLabel.textAlignment = .center
        dateLabel.textColor = .secondaryLabel
        dateLabel.adjustsFontSizeToFitWidth = true
        dateLabel.minimumScaleFactor = 0.6

        addSubview(dateLabel)
        addSubview(timeView)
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

        let unit = min(contentFrame.width, contentFrame.height)
        applyFontIfNeeded(for: unit)

        let dateHeight = ceil(dateLabel.font.lineHeight)
        let spacing = unit * Metrics.dateSpacing

        dateLabel.frame = CGRect(x: contentFrame.minX,
                                 y: contentFrame.minY,
                                 width: contentFrame.width,
                                 height: dateHeight)

        /// 日期下方剩余高度全部交给时间视图，卡片在其中居中
        timeView.frame = CGRect(x: contentFrame.minX,
                                y: dateLabel.bottom + spacing,
                                width: contentFrame.width,
                                height: max(contentFrame.height - dateHeight - spacing, 0.0))
    }

    /// 按组件短边更新字号。短边未变化时跳过，避免每次布局重复设置字体
    private func applyFontIfNeeded(for unit: CGFloat) {
        guard appliedUnit != unit else {
            return
        }

        appliedUnit = unit
        dateLabel.font = .systemFont(ofSize: max(floor(unit * Metrics.dateFont), 1.0), weight: .medium)
    }

    // MARK: - 渲染
    override func update(with dataItem: WSPluginDataItem?) {
        super.update(with: dataItem)

        /// 数据条目承载待展示的时间，缺省时回退到当前时间
        let date = (dataItem as? WSFlipClockDataItem)?.date ?? .now
        dateLabel.text = date.yearMonthDayWeekdaySymbolString()

        /// 首次展示直接落到最终画面，避免从空白卡片翻页；时分变化时才做翻页动画
        timeView.setTime(hour: date.hour, minute: date.minute, animated: hasRenderedTime)
        hasRenderedTime = true
    }
}
