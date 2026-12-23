//
//  GoalReviewFocusDurationView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 专注时长胶囊视图：使用 `TPImageTitleView` 展示计时图标、标题与专注时长
final class GoalReviewFocusDurationView: TPImageTitleView {

    /// 布局配置
    private var config = GoalReviewCardLayoutConfig()

    override func setupSubviews() {
        super.setupSubviews()
        layer.borderWidth = 1.0
        layer.masksToBounds = true
        accessoryPosition = .left
        titleConfig.numberOfLines = 1
        titleConfig.lineBreakMode = .byTruncatingTail
        titleConfig.textAlignment = .left
    }

    func configure(duration: Duration, config: GoalReviewCardLayoutConfig) {
        self.config = config
        let accent = GoalReviewCardColors.focusAccent

        /// 标题与时长合并为富文本，统一由 TPImageTitleView 展示
        let titleAttributed: ASAttributedString = "\(resGetString("Daily Focus"), .font(config.focusDurationTitleFont), .foreground(accent))"
        let spaceAttributed: ASAttributedString = "\(" ", .font(config.focusDurationTitleFont), .foreground(accent))"
        let durationAttributed = ASAttributedString(Duration(duration).attributedTitle(symbolFont: config.focusDurationUnitFont,
                                                                                        symbolColor: accent),
                                                    .font(config.focusDurationFont),
                                                    .foreground(accent))
        title = titleAttributed + spaceAttributed + durationAttributed
        titleConfig.font = config.focusDurationFont
        titleConfig.textColor = accent

        image = resGetImage("schedule_time_24")
        imageConfig.size = config.focusDurationIconSize
        imageConfig.margins = UIEdgeInsets(left: 0.0, right: config.focusDurationIconSpacing)
        imageConfig.shouldRenderImageWithColor = true
        imageConfig.color = accent
        padding = config.focusDurationPadding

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
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let fitSize = super.sizeThatFits(size)
        return CGSize(width: fitSize.width, height: config.focusDurationHeight)
    }
}
