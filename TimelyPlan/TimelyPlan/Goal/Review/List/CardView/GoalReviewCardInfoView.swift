//
//  GoalReviewCardInfoView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 专注时长与状态信息视图
final class GoalReviewCardInfoView: UIView {

    /// 布局配置
    private var config = GoalReviewCardLayoutConfig()

    /// 专注时长视图
    private let focusDurationView = GoalReviewFocusDurationView()

    /// 状态标题标签
    private let stateTitleLabel: TPLabel = {
        let label = TPLabel()
        label.text = resGetString("State")
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        label.textColor = .text3
        return label
    }()

    /// 状态指示视图
    private let stateIndicatorView = GoalReviewStateIndicatorView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        backgroundColor = .clear
        addSubview(focusDurationView)
        addSubview(stateTitleLabel)
        addSubview(stateIndicatorView)
    }

    func apply(_ layout: GoalReviewCardInfoLayout) {
        config = layout.config
        stateTitleLabel.font = config.stateTitleFont
        focusDurationView.configure(duration: layout.review.focusDuration, config: config)
        stateIndicatorView.value = layout.review.state
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0.0, bounds.height > 0.0 else {
            return
        }

        let indicatorSize = stateIndicatorView.intrinsicContentSize
        stateIndicatorView.size = indicatorSize
        stateIndicatorView.right = bounds.width
        stateIndicatorView.centerY = bounds.midY

        let stateTitleWidth = ceil(stateTitleLabel.sizeThatFits(.unlimited).width)
        stateTitleLabel.size = CGSize(width: min(stateTitleWidth, bounds.width), height: bounds.height)
        stateTitleLabel.right = stateIndicatorView.left - config.stateTitleSpacing
        stateTitleLabel.centerY = bounds.midY

        let focusHeight = min(config.focusDurationHeight, bounds.height)
        let maxFocusWidth = max(0.0, stateTitleLabel.left - 12.0)
        let focusSize = focusDurationView.sizeThatFits(CGSize(width: maxFocusWidth, height: focusHeight))
        focusDurationView.frame = CGRect(x: 0.0,
                                         y: (bounds.height - focusHeight) / 2.0,
                                         width: max(0.0, min(ceil(focusSize.width), maxFocusWidth)),
                                         height: focusHeight)
    }
}
