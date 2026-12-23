//
//  GoalReviewFocusDurationView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 专注时长胶囊视图：计时图标 + 标题 + 专注时长
final class GoalReviewFocusDurationView: UIView {

    /// 布局配置
    private var config = GoalReviewCardLayoutConfig()

    /// 计时图标
    private let iconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = resGetImage("schedule_time_24")?.withRenderingMode(.alwaysTemplate)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    /// 标题标签
    private let titleLabel: TPLabel = {
        let label = TPLabel()
        label.text = resGetString("Daily Focus")
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        return label
    }()

    /// 时长标签
    private let durationLabel: TPLabel = {
        let label = TPLabel()
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        layer.borderWidth = 1.0
        layer.masksToBounds = true
        addSubview(iconView)
        addSubview(titleLabel)
        addSubview(durationLabel)
    }

    func configure(duration: Duration, config: GoalReviewCardLayoutConfig) {
        self.config = config
        let accent = GoalReviewCardColors.focusAccent

        titleLabel.font = config.focusDurationTitleFont
        titleLabel.textColor = accent
        iconView.tintColor = accent

        durationLabel.font = config.focusDurationFont
        durationLabel.textColor = accent
        durationLabel.attributed.text = Duration(duration).attributedTitle(symbolFont: config.focusDurationUnitFont,
                                                                            symbolColor: accent)
        updateColors()
        setNeedsLayout()
    }

    private func updateColors() {
        let accent = GoalReviewCardColors.focusAccent
        backgroundColor = accent.withAlphaComponent(0.12)
        layer.borderColor = accent.withAlphaComponent(0.35).cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0.0, bounds.height > 0.0 else {
            return
        }

        updateColors()
        layer.cornerRadius = bounds.height / 2.0

        let iconSize = config.focusDurationIconSize
        iconView.size = iconSize
        iconView.left = config.focusDurationPadding.left
        iconView.centerY = bounds.midY

        let titleLeft = iconView.right + config.focusDurationIconSpacing
        let durationWidth = ceil(durationLabel.sizeThatFits(.unlimited).width)
        let fixedWidth = titleLeft + config.focusDurationTitleSpacing + config.focusDurationPadding.right
        let maxTitleWidth = max(0.0, bounds.width - fixedWidth - durationWidth)
        let titleWidth = min(ceil(titleLabel.sizeThatFits(.unlimited).width), maxTitleWidth)
        titleLabel.size = CGSize(width: titleWidth, height: bounds.height)
        titleLabel.left = titleLeft
        titleLabel.centerY = bounds.midY

        let durationLeft = titleLabel.right + config.focusDurationTitleSpacing
        durationLabel.size = CGSize(width: max(0.0, bounds.width - config.focusDurationPadding.right - durationLeft),
                                    height: bounds.height)
        durationLabel.left = durationLeft
        durationLabel.centerY = bounds.midY
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let titleWidth = ceil(titleLabel.sizeThatFits(.unlimited).width)
        let durationWidth = ceil(durationLabel.sizeThatFits(.unlimited).width)
        let width = config.focusDurationPadding.horizontalLength
            + config.focusDurationIconSize.width
            + config.focusDurationIconSpacing
            + titleWidth
            + config.focusDurationTitleSpacing
            + durationWidth
        return CGSize(width: width, height: config.focusDurationHeight)
    }
}
