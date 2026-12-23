//
//  GoalReviewDiagnosisBadgeView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import UIKit

/// 诊断标签视图：图标 + 诊断标题，背景与边框使用诊断主色透明度
final class GoalReviewDiagnosisBadgeView: UIView {

    /// 布局配置
    private var config = GoalReviewCardLayoutConfig()

    /// 图标视图
    private let iconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = resGetImage("checkmark_circle_fill_24")?.withRenderingMode(.alwaysTemplate)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    /// 标题标签
    private let titleLabel: TPLabel = {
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
    }

    func configure(title: String,
                   color: UIColor,
                   config: GoalReviewCardLayoutConfig) {
        self.config = config
        titleLabel.text = title
        titleLabel.font = config.diagnosisFont
        titleLabel.textColor = color
        iconView.tintColor = color
        updateColors()
        setNeedsLayout()
    }

    private func updateColors() {
        guard let color = titleLabel.textColor else {
            return
        }

        backgroundColor = color.withAlphaComponent(0.12)
        layer.borderColor = color.withAlphaComponent(0.35).cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateColors()
        layer.cornerRadius = bounds.height / 2.0

        let iconSize = config.diagnosisIconSize
        iconView.size = iconSize
        iconView.left = config.diagnosisPadding.left
        iconView.centerY = bounds.midY

        let labelLeft = iconView.right + config.diagnosisIconSpacing
        let labelWidth = max(0.0, bounds.width - labelLeft - config.diagnosisPadding.right)
        titleLabel.size = CGSize(width: labelWidth, height: bounds.height)
        titleLabel.left = labelLeft
        titleLabel.centerY = bounds.midY
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let labelMaxWidth = max(0.0,
                                size.width
                                    - config.diagnosisPadding.horizontalLength
                                    - config.diagnosisIconSize.width
                                    - config.diagnosisIconSpacing)
        let labelSize = titleLabel.sizeThatFits(CGSize(width: labelMaxWidth, height: size.height))
        let width = config.diagnosisPadding.horizontalLength
            + config.diagnosisIconSize.width
            + config.diagnosisIconSpacing
            + min(ceil(labelSize.width), labelMaxWidth)
        return CGSize(width: width, height: size.height)
    }
}
