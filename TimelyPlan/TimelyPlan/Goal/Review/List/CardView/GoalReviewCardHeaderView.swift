//
//  GoalReviewCardHeaderView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 目标复盘卡片头部视图：时间 + 诊断标签 + 更多按钮
final class GoalReviewCardHeaderView: UIView {

    /// 点击更多按钮回调
    var didClickMore: (() -> Void)?

    /// 布局配置
    private var config = GoalReviewCardLayoutConfig()

    /// 时间标签
    private let timeLabel: TPLabel = {
        let label = TPLabel()
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        label.textColor = .text1
        return label
    }()

    /// 诊断标签
    private let diagnosisBadgeView = GoalReviewDiagnosisBadgeView()

    /// 更多按钮
    lazy var moreButton: TPDefaultButton = {
        let button = TPDefaultButton.moreButton()
        button.image = resGetImage("ellipsis_circle_fill_24")
        button.imageConfig.color = Color(light: 0x1d2129, 0.8, dark: 0xffffff, 0.8)
        button.addTarget(self, action: #selector(clickMore(_:)), for: .touchUpInside)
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
        backgroundColor = .clear
        addSubview(timeLabel)
        addSubview(diagnosisBadgeView)
        addSubview(moreButton)
    }

    func apply(_ layout: GoalReviewCardInfoLayout) {
        config = layout.config
        timeLabel.font = config.timeFont
        timeLabel.text = layout.timeText
        diagnosisBadgeView.configure(title: layout.diagnosisTitle,
                                     iconName: layout.diagnosisIconName,
                                     color: layout.diagnosisColor,
                                     config: config)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0.0, bounds.height > 0.0 else {
            return
        }

        moreButton.size = config.moreButtonSize
        moreButton.right = bounds.width
        moreButton.centerY = bounds.midY

        let maxContentRight = max(0.0, moreButton.left - config.moreButtonLeftMargin)
        let timeWidth = min(ceil(timeLabel.sizeThatFits(CGSize(width: maxContentRight,
                                                              height: bounds.height)).width),
                            maxContentRight)
        timeLabel.size = CGSize(width: max(0.0, timeWidth), height: bounds.height)
        timeLabel.left = 0.0
        timeLabel.centerY = bounds.midY

        let badgeLeft = timeLabel.right + config.diagnosisLeftMargin
        let maxBadgeWidth = max(0.0, maxContentRight - badgeLeft)
        let badgeHeight = min(config.diagnosisHeight, bounds.height)
        let badgeSize = diagnosisBadgeView.sizeThatFits(CGSize(width: maxBadgeWidth,
                                                               height: badgeHeight))
        diagnosisBadgeView.isHidden = maxBadgeWidth <= 0.0
        diagnosisBadgeView.size = CGSize(width: min(ceil(badgeSize.width), maxBadgeWidth),
                                         height: badgeHeight)
        diagnosisBadgeView.left = badgeLeft
        diagnosisBadgeView.centerY = bounds.midY
    }

    /// 点击更多
    @objc private func clickMore(_ button: UIButton) {
        didClickMore?()
        
    }
}
