//
//  GoalReviewCardView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 目标复盘卡片颜色
enum GoalReviewCardColors {

    /// 专注时长主色
    static let focusAccent = Color(light: 0x6D5BD0, dark: 0xB8A8F5)

    /// 快照面板背景色
    static let panelBackground = Color(light: 0xF7F8FA, 1.0, dark: 0xffffff, 0.05)

    /// 分隔线 / 面板边框颜色
    static let separator = Color(light: 0x000000, 0.06, dark: 0xffffff, 0.08)
    
    static let selectedSeparator = Color(light: 0x000000, 0.08, dark: 0xffffff, 0.1)
}

/// 目标复盘卡片视图
///
/// 模块划分：
/// 1. `headerView`：时间、诊断信息、更多按钮
/// 2. `summaryLabel`：总结文本（最多 3 行）
/// 3. `infoView`：专注时长视图 + 状态信息视图
/// 4. `snapshotView`：快照信息视图列表（无快照时不显示，超出最大显示限制时显示查看更多区域）
final class GoalReviewCardView: UIView {

    /// 当前布局对象
    var layout: GoalReviewCardInfoLayout? {
        didSet {
            reloadData()
        }
    }

    /// 点击更多按钮回调
    var didClickMore: ((GoalReview) -> Void)?

    /// 点击查看全部快照回调
    var didClickViewAllSnapshots: ((GoalReview) -> Void)?

    /// 更多按钮
    var moreButton: TPDefaultButton {
        return headerView.moreButton
    }

    /// 头部视图
    private let headerView = GoalReviewCardHeaderView()

    /// 总结标签
    private let summaryLabel: TPLabel = {
        let label = TPLabel()
        label.numberOfLines = 3
        label.lineBreakMode = .byTruncatingTail
        label.textColor = .text1
        return label
    }()

    /// 专注时长与状态视图
    private let infoView = GoalReviewCardInfoView()

    /// 快照信息视图
    private let snapshotView = GoalReviewCardSnapshotView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        backgroundColor = .clear
        addSubview(headerView)
        addSubview(summaryLabel)
        addSubview(infoView)
        addSubview(snapshotView)

        headerView.didClickMore = { [weak self] in
            guard let self = self, let review = self.layout?.review else {
                return
            }

            self.didClickMore?(review)
        }

        snapshotView.didClickViewAll = { [weak self] in
            guard let self = self, let review = self.layout?.review else {
                return
            }

            self.didClickViewAllSnapshots?(review)
        }
    }

    // MARK: - Data

    private func reloadData() {
        guard let layout = layout else {
            summaryLabel.text = nil
            return
        }

        headerView.apply(layout)
        summaryLabel.font = layout.config.summaryFont
        summaryLabel.numberOfLines = layout.config.summaryLinesCount
        summaryLabel.text = layout.review.summary
        infoView.apply(layout)
        snapshotView.apply(layout)
        setNeedsLayout()
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let layout = layout else {
            return
        }

        headerView.frame = layout.headerFrame
        summaryLabel.isHidden = layout.summaryHeight <= 0.0
        summaryLabel.frame = layout.summaryFrame
        infoView.frame = layout.infoFrame
        snapshotView.isHidden = layout.isSnapshotHidden
        snapshotView.frame = layout.snapshotFrame
    }
}
