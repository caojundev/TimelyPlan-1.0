//
//  GoalOverviewCardView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/16.
//

import Foundation
import UIKit

/// 目标计划概览卡片
///
/// 仅包含进度双环、圆心状态、图例与状态提示四个视图。
/// 布局全部在 `layoutSubviews` 中手动完成，`sizeThatFits` 与布局共用同一份计算。
final class GoalOverviewCardView: UIView {

    // MARK: - 布局常量

    private enum Metrics {
        /// 卡片内间距
        static let padding: CGFloat = 20.0
        /// 双环与图例的间距
        static let ringToLegend: CGFloat = 14.0
        /// 图例与状态提示的间距
        static let legendToNote: CGFloat = 13.0
    }

    // MARK: - 子视图

    private let theme: GoalSummaryTheme

    private let ringView = GoalSummaryRingView()
    private let centerView = GoalSummaryRingCenterView()
    private let legendView = GoalSummaryLegendView()
    private let noteView = GoalSummaryNoteView()

    // MARK: - 初始化

    init(theme: GoalSummaryTheme = .standard, ringMetrics: GoalSummaryRingMetrics = .regular) {
        self.theme = theme
        super.init(frame: .zero)

        ringView.metrics = ringMetrics
        ringView.theme = theme
        legendView.theme = theme

        commonInit()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func commonInit() {
        addSubview(ringView)
        addSubview(centerView)
        addSubview(legendView)
        addSubview(noteView)
    }

    // MARK: - 配置

    /// 使用快照刷新目标概览卡片
    func configure(with snapshot: GoalPlanOverviewSnapshot) {
        let accent = theme.accent(for: snapshot.status)
        let metrics = ringView.metrics

        /// 外环 = 时间进度；内环 = 目标完成进度
        ringView.rings = [
            GoalSummaryRingView.Ring(radius: metrics.outerRadius,
                                     lineWidth: metrics.outerLineWidth,
                                     progress: CGFloat(snapshot.timeProgress),
                                     color: theme.timeAccent),
            GoalSummaryRingView.Ring(radius: metrics.innerRadius,
                                     lineWidth: metrics.innerLineWidth,
                                     progress: CGFloat(snapshot.goalProgress),
                                     color: accent)
        ]

        /// 圆心只表达状态
        centerView.configure(status: snapshot.status, accent: accent)

        /// 目标完成进度不显示副标题；时间进度显示信息保持不变
        legendView.items = [
            .init(color: accent,
                  title: resGetString("Goal Completion Progress"),
                  subtitle: nil,
                  value: snapshot.goalPercentText),
            .init(color: theme.timeAccent,
                  title: resGetString("Time Progress"),
                  subtitle: snapshot.timeSubtitle,
                  value: snapshot.timePercentText)
        ]

        noteView.configure(text: snapshot.status.hint,
                           symbolName: snapshot.status.symbolName,
                           tint: accent)

        setNeedsLayout()
    }

    // MARK: - 布局

    private struct LayoutResult {
        var ring = CGRect.zero
        var legend = CGRect.zero
        var note = CGRect.zero
        var totalHeight: CGFloat = 0.0
    }

    private func makeFrames(forWidth width: CGFloat) -> LayoutResult {
        var result = LayoutResult()

        let contentWidth = max(width - Metrics.padding * 2.0, 0.0)
        var y = Metrics.padding

        /// 双环（水平居中）
        let side = ringView.metrics.side
        result.ring = CGRect(x: (width - side) / 2.0, y: y, width: side, height: side)
        y = result.ring.maxY

        /// 图例
        y += Metrics.ringToLegend
        result.legend = CGRect(x: Metrics.padding, y: y, width: contentWidth, height: legendView.preferredHeight)
        y = result.legend.maxY

        /// 状态提示
        y += Metrics.legendToNote
        result.note = CGRect(x: Metrics.padding, y: y, width: contentWidth, height: noteView.height(for: contentWidth))
        y = result.note.maxY

        result.totalHeight = y + Metrics.padding
        return result
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0.0 else {
            return
        }

        let frames = makeFrames(forWidth: bounds.width)
        ringView.frame = frames.ring
        centerView.frame = frames.ring
        legendView.frame = frames.legend
        noteView.frame = frames.note
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let width = size.width > 0.0 ? size.width : UIScreen.main.bounds.width
        return CGSize(width: width, height: makeFrames(forWidth: width).totalHeight)
    }
}
