//
//  GoalReviewDiagnosisBadgeView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 诊断标签视图：使用 `TPImageTitleView` 展示图标与诊断标题，背景与边框使用诊断主色透明度
final class GoalReviewDiagnosisBadgeView: TPImageTitleView {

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

    func configure(title: String,
                   iconName: String?,
                   color: UIColor,
                   config: GoalReviewCardLayoutConfig) {
        self.config = config
        self.title = title
        titleConfig.font = config.diagnosisFont
        titleConfig.textColor = color
        imageName = iconName
        imageConfig.size = config.diagnosisIconSize
        imageConfig.margins = UIEdgeInsets(left: 0.0, right: config.diagnosisIconSpacing)
        imageConfig.shouldRenderImageWithColor = true
        imageConfig.color = color
        padding = config.diagnosisPadding
        updateColors()
        setNeedsLayout()
    }

    private func updateColors() {
        guard let color = titleConfig.textColor else {
            return
        }

        backgroundColor = color.withAlphaComponent(0.12)
        layer.borderColor = color.withAlphaComponent(0.35).cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateColors()
        layer.cornerRadius = bounds.height / 2.0
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let fitSize = super.sizeThatFits(size)
        return CGSize(width: fitSize.width, height: config.diagnosisHeight)
    }
}
