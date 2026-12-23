//
//  GoalReviewCardLayoutManager.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 目标复盘卡片布局配置
struct GoalReviewCardLayoutConfig: Equatable {

    /// 卡片内间距
    var padding: UIEdgeInsets = UIEdgeInsets(horizontal: 16.0, vertical: 16.0)

    /// 最小高度
    var minimumHeight: CGFloat = 96.0

    // MARK: - 头部

    /// 头部高度
    var headerHeight: CGFloat = 26.0

    /// 时间字体
    var timeFont: UIFont = .boldSystemFont(ofSize: 17.0)

    /// 诊断标签高度
    var diagnosisHeight: CGFloat = 26.0

    /// 诊断标签水平内边距
    var diagnosisPadding: UIEdgeInsets = UIEdgeInsets(horizontal: 9.0)

    /// 诊断标签图标尺寸
    var diagnosisIconSize: CGSize = CGSize(value: 14.0)

    /// 诊断标签图标与文本间距
    var diagnosisIconSpacing: CGFloat = 4.0

    /// 诊断标签字体
    var diagnosisFont: UIFont = .boldSystemFont(ofSize: 13.0)

    /// 时间与诊断标签间距
    var diagnosisLeftMargin: CGFloat = 10.0

    /// 更多按钮尺寸
    var moreButtonSize: CGSize = CGSize(value: 24.0)

    /// 更多按钮与诊断标签间距
    var moreButtonLeftMargin: CGFloat = 8.0

    // MARK: - 总结

    /// 总结字体
    var summaryFont: UIFont = .systemFont(ofSize: 15.0)

    /// 总结最大行数
    var summaryLinesCount: Int = 3

    /// 总结顶部间距
    var summaryTopMargin: CGFloat = 10.0

    // MARK: - 专注时长与状态

    /// 信息视图顶部间距
    var infoTopMargin: CGFloat = 12.0

    /// 信息视图高度
    var infoHeight: CGFloat = 28.0

    /// 专注时长胶囊高度
    var focusDurationHeight: CGFloat = 28.0

    /// 专注时长胶囊水平内边距
    var focusDurationPadding: UIEdgeInsets = UIEdgeInsets(horizontal: 10.0)

    /// 专注时长图标尺寸
    var focusDurationIconSize: CGSize = CGSize(value: 14.0)

    /// 专注时长图标与标题间距
    var focusDurationIconSpacing: CGFloat = 5.0

    /// 专注时长标题与数值间距
    var focusDurationTitleSpacing: CGFloat = 8.0

    /// 专注时长标题字体
    var focusDurationTitleFont: UIFont = .systemFont(ofSize: 13.0, weight: .medium)

    /// 专注时长数值字体
    var focusDurationFont: UIFont = .boldSystemFont(ofSize: 14.0)

    /// 专注时长单位字体
    var focusDurationUnitFont: UIFont = .systemFont(ofSize: 11.0, weight: .semibold)

    /// 状态标题字体
    var stateTitleFont: UIFont = .systemFont(ofSize: 13.0)

    /// 状态标题与状态指示视图间距
    var stateTitleSpacing: CGFloat = 8.0

    // MARK: - 快照

    /// 快照区块顶部间距
    var snapshotTopMargin: CGFloat = 12.0

    /// 快照区块内边距
    var snapshotPadding: UIEdgeInsets = UIEdgeInsets(horizontal: 12.0, vertical: 10.0)

    /// 快照区块标题高度
    var snapshotHeaderHeight: CGFloat = 20.0

    /// 快照行高度
    var snapshotRowHeight: CGFloat = 40.0

    /// 快照行间距
    var snapshotRowSpacing: CGFloat = 0.0

    /// 快照最大显示数量
    var snapshotMaxVisibleCount: Int = 3

    /// 快照查看更多区块顶部间距
    var snapshotFooterTopMargin: CGFloat = 8.0

    /// 快照查看更多区块高度
    var snapshotFooterHeight: CGFloat = 32.0

    static var normal: GoalReviewCardLayoutConfig {
        return GoalReviewCardLayoutConfig()
    }
}

/// 目标复盘卡片布局管理器
class GoalReviewCardLayoutManager {

    /// 约束宽度
    var width: CGFloat = 0.0

    /// 布局配置信息
    var config = GoalReviewCardLayoutConfig()

    /// 布局缓存字典
    private var layouts: [String: GoalReviewCardInfoLayout] = [:]

    /// 获取目标复盘对应的布局对象
    func layout(for review: GoalReview) -> GoalReviewCardInfoLayout {
        let identifier = review.identifier
        var layout = layouts[identifier]
        if layout == nil || layout?.review !== review {
            layout = GoalReviewCardInfoLayout(review: review)
            layouts[identifier] = layout
        }

        layout?.width = width
        layout?.config = config
        layout?.layoutIfNeeded()
        return layout!
    }

    /// 标记需要重新布局
    func setNeedsLayout(for reviews: [GoalReview]) {
        for review in reviews {
            let layout = layouts[review.identifier]
            layout?.setNeedsLayout()
        }
    }

    /// 标记单个复盘需要重新布局
    func setNeedsLayout(for review: GoalReview) {
        let layout = layouts[review.identifier]
        layout?.setNeedsLayout()
    }

    /// 移除复盘的布局缓存
    func removeLayout(for review: GoalReview) {
        layouts.removeValue(forKey: review.identifier)
    }

    /// 移除布局缓存
    func removeLayout(for reviews: [GoalReview]) {
        for review in reviews {
            layouts.removeValue(forKey: review.identifier)
        }
    }

    /// 移除所有布局缓存
    func removeAllLayouts() {
        layouts.removeAll()
    }
}

/// 目标复盘卡片布局信息
class GoalReviewCardInfoLayout {

    /// 约束宽度
    var width: CGFloat = 0.0 {
        didSet {
            if width != oldValue {
                setNeedsLayout()
            }
        }
    }

    /// 布局配置信息
    var config = GoalReviewCardLayoutConfig() {
        didSet {
            if config != oldValue {
                setNeedsLayout()
            }
        }
    }

    /// 尺寸
    var size: CGSize {
        return CGSize(width: width, height: height)
    }

    /// 高度
    private(set) var height: CGFloat = 0.0

    // MARK: - 模块位置

    /// 头部视图位置
    private(set) var headerFrame: CGRect = .zero

    /// 总结标签位置
    private(set) var summaryFrame: CGRect = .zero

    /// 专注时长与状态视图位置
    private(set) var infoFrame: CGRect = .zero

    /// 快照信息视图位置
    private(set) var snapshotFrame: CGRect = .zero

    // MARK: - 头部信息

    /// 时间文本
    private(set) var timeText: String = ""

    /// 诊断标题文本
    private(set) var diagnosisTitle: String = ""

    /// 诊断主色
    private(set) var diagnosisColor: UIColor = .primary

    // MARK: - 总结信息

    /// 总结高度
    private(set) var summaryHeight: CGFloat = 0.0

    // MARK: - 专注时长与状态信息

    /// 信息视图高度
    private(set) var infoHeight: CGFloat = 0.0

    // MARK: - 快照信息

    /// 当前显示的快照
    private(set) var visibleSnapshots: [GoalReview.Snapshot] = []

    /// 快照总数
    private(set) var snapshotCount: Int = 0

    /// 被隐藏的快照数量
    private(set) var hiddenSnapshotCount: Int = 0

    /// 是否显示查看更多快照区域
    private(set) var hasSnapshotFooter: Bool = false

    /// 快照区块标题高度
    private(set) var snapshotHeaderHeight: CGFloat = 0.0

    /// 快照列表高度
    private(set) var snapshotRowsHeight: CGFloat = 0.0

    /// 查看更多快照区域高度（包含顶部间距）
    private(set) var snapshotFooterHeight: CGFloat = 0.0

    /// 快照区块高度
    private(set) var snapshotSectionHeight: CGFloat = 0.0

    /// 快照区块是否隐藏
    var isSnapshotHidden: Bool {
        return snapshotCount == 0
    }

    /// 目标复盘
    let review: GoalReview

    /// 是否需要布局
    private var _shouldLayout: Bool = true

    /// 上次布局时的编辑内容
    private var cachedEditingReview: GoalEditingReview?

    init(review: GoalReview) {
        self.review = review
    }

    func setNeedsLayout() {
        _shouldLayout = true
    }

    private var shouldLayout: Bool {
        return _shouldLayout || cachedEditingReview != review.editingReview
    }

    func layoutIfNeeded() {
        guard shouldLayout else {
            return
        }

        layout()
    }

    /// 计算布局
    func layout() {
        let config = self.config
        let contentWidth = width - config.padding.horizontalLength
        guard contentWidth > 0.0 else {
            return
        }

        layoutHeader()
        layoutSummary(with: config, contentWidth: contentWidth)
        layoutSnapshots(with: config)
        self.infoHeight = config.infoHeight

        var offsetY = config.padding.top
        headerFrame = CGRect(x: config.padding.left,
                             y: offsetY,
                             width: contentWidth,
                             height: config.headerHeight)
        offsetY = headerFrame.maxY

        if summaryHeight > 0.0 {
            offsetY += config.summaryTopMargin
            summaryFrame = CGRect(x: config.padding.left,
                                  y: offsetY,
                                  width: contentWidth,
                                  height: summaryHeight)
            offsetY = summaryFrame.maxY
        } else {
            summaryFrame = .zero
        }

        offsetY += config.infoTopMargin
        infoFrame = CGRect(x: config.padding.left,
                           y: offsetY,
                           width: contentWidth,
                           height: infoHeight)
        offsetY = infoFrame.maxY

        if snapshotSectionHeight > 0.0 {
            offsetY += config.snapshotTopMargin
            snapshotFrame = CGRect(x: config.padding.left,
                                   y: offsetY,
                                   width: contentWidth,
                                   height: snapshotSectionHeight)
            offsetY = snapshotFrame.maxY
        } else {
            snapshotFrame = .zero
        }

        height = max(offsetY + config.padding.bottom, config.minimumHeight)
        _shouldLayout = false
        cachedEditingReview = review.editingReview
    }

    /// 计算头部信息
    private func layoutHeader() {
        let date = review.reviewDate ?? review.creationDate
        timeText = date?.timeString ?? ""
        diagnosisTitle = review.diagnosis.title
        diagnosisColor = review.diagnosis.cardColor
    }

    /// 计算总结高度
    private func layoutSummary(with config: GoalReviewCardLayoutConfig, contentWidth: CGFloat) {
        let summary = review.summary?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !summary.isEmpty else {
            summaryHeight = 0.0
            return
        }

        let summarySize: CGSize = .boundingSize(string: summary,
                                                font: config.summaryFont,
                                                constraintWidth: contentWidth,
                                                linesCount: config.summaryLinesCount)
        summaryHeight = summarySize.height
    }

    /// 计算快照区块信息
    private func layoutSnapshots(with config: GoalReviewCardLayoutConfig) {
        let snapshots = review.snapshots ?? []
        snapshotCount = snapshots.count

        guard !snapshots.isEmpty else {
            visibleSnapshots = []
            hiddenSnapshotCount = 0
            hasSnapshotFooter = false
            snapshotHeaderHeight = 0.0
            snapshotRowsHeight = 0.0
            snapshotFooterHeight = 0.0
            snapshotSectionHeight = 0.0
            return
        }

        let maxVisibleCount = max(0, config.snapshotMaxVisibleCount)
        let visibleCount = min(snapshots.count, maxVisibleCount)
        visibleSnapshots = Array(snapshots.prefix(visibleCount))
        hiddenSnapshotCount = max(0, snapshots.count - visibleCount)
        hasSnapshotFooter = snapshots.count > maxVisibleCount

        snapshotHeaderHeight = config.snapshotHeaderHeight
        snapshotRowsHeight = CGFloat(visibleCount) * config.snapshotRowHeight
        if visibleCount > 1 {
            snapshotRowsHeight += CGFloat(visibleCount - 1) * config.snapshotRowSpacing
        }
        snapshotFooterHeight = hasSnapshotFooter
            ? config.snapshotFooterTopMargin + config.snapshotFooterHeight
            : 0.0
        snapshotSectionHeight = config.snapshotPadding.verticalLength
            + snapshotHeaderHeight
            + snapshotRowsHeight
            + snapshotFooterHeight
    }
}

// MARK: - 诊断展示色

extension GoalReview.Diagnosis {

    /// 卡片诊断标签主色
    var cardColor: UIColor {
        switch self {
        case .smooth:
            return Color(light: 0x16A34A, dark: 0x4ADE80)
        case .average:
            return Color(light: 0xD97706, dark: 0xFBBF24)
        case .blocked:
            return Color(light: 0xDC2626, dark: 0xF87171)
        }
    }
}
