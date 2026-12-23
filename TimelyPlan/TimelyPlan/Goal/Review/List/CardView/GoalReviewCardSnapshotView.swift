//
//  GoalReviewCardSnapshotView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 快照信息视图：包含标题、快照列表以及查看更多区域
final class GoalReviewCardSnapshotView: UIView {

    /// 点击查看全部快照回调
    var didClickViewAll: (() -> Void)?

    /// 当前布局
    private var layout: GoalReviewCardInfoLayout?

    /// 快照视图池
    private var snapshotViews: [GoalReviewSnapshotView] = []

    /// 标题标签
    private let titleLabel: TPLabel = {
        let label = TPLabel()
        label.font = .systemFont(ofSize: 12.0, weight: .medium)
        label.textColor = .text3
        label.numberOfLines = 1
        return label
    }()

    /// 数量标签
    private let countLabel: TPLabel = {
        let label = TPLabel()
        label.font = .systemFont(ofSize: 12.0, weight: .medium)
        label.textColor = .text3
        label.textAlignment = .right
        label.numberOfLines = 1
        return label
    }()

    /// 分隔线视图
    private let separatorLineView: UIView = {
        let view = UIView()
        view.backgroundColor = GoalReviewCardColors.separator
        return view
    }()

    /// 隐藏数量标签
    private let hiddenLabel: TPLabel = {
        let label = TPLabel()
        label.font = .systemFont(ofSize: 12.0, weight: .medium)
        label.textColor = .text3
        label.numberOfLines = 1
        return label
    }()

    /// 查看全部按钮
    private lazy var viewAllButton: TPDefaultButton = {
        let button = TPDefaultButton()
        button.titleConfig.font = .boldSystemFont(ofSize: 12.0)
        button.titleConfig.textColor = .primary
        button.image = resGetImage("chevron_right_16")
        button.imageConfig.color = .primary
        button.imageConfig.size = CGSize(value: 12.0)
        button.imageConfig.margins = UIEdgeInsets(left: 2.0)
        button.imagePosition = .right
        button.preferredTappedScale = 0.92
        button.hitTestEdgeInsets = UIEdgeInsets(value: -8.0)
        button.addTarget(self, action: #selector(clickViewAll(_:)), for: .touchUpInside)
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        backgroundColor = GoalReviewCardColors.panelBackground
        layer.cornerRadius = 12.0
        layer.borderWidth = 1.0
        layer.borderColor = GoalReviewCardColors.separator.cgColor
        layer.masksToBounds = true

        titleLabel.text = resGetString("Task Snapshots")
        addSubview(titleLabel)
        addSubview(countLabel)
        addSubview(separatorLineView)
        addSubview(hiddenLabel)
        addSubview(viewAllButton)
    }

    func apply(_ layout: GoalReviewCardInfoLayout) {
        self.layout = layout
        titleLabel.text = resGetString("Task Snapshots")
        countLabel.text = String(format: resGetString("%ld items"), layout.snapshotCount)
        updateSnapshotViews(layout.visibleSnapshots)
        hiddenLabel.text = String(format: resGetString("Remaining %ld items"), layout.hiddenSnapshotCount)
        viewAllButton.title = String(format: resGetString("View All %ld"), layout.snapshotCount)
        separatorLineView.isHidden = !layout.hasSnapshotFooter
        hiddenLabel.isHidden = !layout.hasSnapshotFooter
        viewAllButton.isHidden = !layout.hasSnapshotFooter
        setNeedsLayout()
    }

    /// 更新快照视图
    private func updateSnapshotViews(_ snapshots: [GoalReview.Snapshot]) {
        if snapshotViews.count < snapshots.count {
            for _ in snapshotViews.count..<snapshots.count {
                let view = makeSnapshotView()
                insertSubview(view, belowSubview: separatorLineView)
                snapshotViews.append(view)
            }
        }

        for (index, view) in snapshotViews.enumerated() {
            if index < snapshots.count {
                view.isHidden = false
                view.configure(with: snapshots[index])
            } else {
                view.isHidden = true
                view.snapshot = nil
            }
        }
    }

    private func makeSnapshotView() -> GoalReviewSnapshotView {
        let view = GoalReviewSnapshotView()
        view.padding = UIEdgeInsets(top: 8.0, left: 0.0, bottom: 8.0, right: 0.0)
        view.titleConfig.font = .systemFont(ofSize: 14.0, weight: .medium)
        view.titleConfig.textColor = .text1
        return view
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let layout = layout, bounds.width > 0.0, bounds.height > 0.0 else {
            return
        }

        let config = layout.config
        let insets = config.snapshotPadding
        let contentWidth = max(0.0, bounds.width - insets.horizontalLength)
        var offsetY = insets.top

        /// 标题行
        let headerHeight = layout.snapshotHeaderHeight
        let titleWidth = min(ceil(titleLabel.sizeThatFits(.unlimited).width), contentWidth)
        titleLabel.size = CGSize(width: titleWidth, height: headerHeight)
        titleLabel.left = insets.left
        titleLabel.centerY = offsetY + headerHeight / 2.0

        let countWidth = min(ceil(countLabel.sizeThatFits(.unlimited).width),
                             max(0.0, contentWidth - titleWidth - 6.0))
        countLabel.size = CGSize(width: countWidth, height: headerHeight)
        countLabel.right = bounds.width - insets.right
        countLabel.centerY = offsetY + headerHeight / 2.0
        offsetY += headerHeight

        /// 快照列表
        let visibleCount = layout.visibleSnapshots.count
        for (index, snapshotView) in snapshotViews.enumerated() {
            guard index < visibleCount else {
                snapshotView.isHidden = true
                continue
            }

            snapshotView.isHidden = false
            snapshotView.frame = CGRect(x: insets.left,
                                        y: offsetY,
                                        width: contentWidth,
                                        height: config.snapshotRowHeight)
            offsetY += config.snapshotRowHeight
            if index < visibleCount - 1 {
                offsetY += config.snapshotRowSpacing
            }
        }

        /// 查看更多区域
        guard layout.hasSnapshotFooter else {
            return
        }

        let footerTop = offsetY + config.snapshotFooterTopMargin
        let footerHeight = config.snapshotFooterHeight
        let pixel = 1.0 / UIScreen.main.scale
        separatorLineView.frame = CGRect(x: insets.left,
                                         y: footerTop,
                                         width: contentWidth,
                                         height: pixel)

        let buttonWidth = min(ceil(viewAllButton.sizeThatFits(.unlimited).width), contentWidth)
        viewAllButton.frame = CGRect(x: bounds.width - insets.right - buttonWidth,
                                     y: footerTop,
                                     width: buttonWidth,
                                     height: footerHeight)

        let hiddenMaxWidth = max(0.0, viewAllButton.left - insets.left - 8.0)
        let hiddenWidth = min(ceil(hiddenLabel.sizeThatFits(.unlimited).width), hiddenMaxWidth)
        hiddenLabel.frame = CGRect(x: insets.left,
                                   y: footerTop,
                                   width: hiddenWidth,
                                   height: footerHeight)
    }

    /// 点击查看全部
    @objc private func clickViewAll(_ button: UIButton) {
        didClickViewAll?()
    }
}
