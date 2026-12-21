//
//  GoalReviewSnapshotView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/21.
//

import Foundation
import UIKit

/// 复盘快照视图：左侧为快照颜色视图，中间为标题，右侧为完成量标签
final class GoalReviewSnapshotView: TPColorInfoView {

    private enum Metrics {
        /// 左侧颜色条尺寸
        static let colorBarSize = CGSize(width: 4.0, height: 18.0)
        /// 左侧颜色条外边距
        static let colorBarMargins = UIEdgeInsets(left: 0.0, right: 10.0)
        /// 完成量标签内边距
        static let amountInsets = UIEdgeInsets(horizontal: 8.0, vertical: 4.0)
        /// 完成量标签外边距
        static let amountMargins = UIEdgeInsets(left: 10.0, right: 0.0)
        /// 完成量标签边框宽度
        static let amountBorderWidth: CGFloat = 1.0
        /// 内容内边距
        static let padding = UIEdgeInsets(horizontal: 12.0, vertical: 8.0)
        /// 正数主色
        static let positiveColor = UIColor(hex: 0x34D399)
        /// 负数主色
        static let negativeColor = UIColor(hex: 0xF87171)
    }

    /// 完成量标签
    private let amountLabel: TPLabel = {
        let label = TPLabel()
        label.font = BOLD_SMALL_SYSTEM_FONT
        label.textAlignment = .center
        label.numberOfLines = 1
        label.edgeInsets = Metrics.amountInsets
        label.layer.borderWidth = Metrics.amountBorderWidth
        label.layer.masksToBounds = true
        return label
    }()

    /// 当前展示的快照
    var snapshot: GoalReview.Snapshot? {
        didSet {
            updateSnapshot()
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        padding = Metrics.padding
        rightAccessoryView = amountLabel
        rightAccessorySize = .zero
        rightAccessoryMargins = Metrics.amountMargins
    }

    /// 使用快照刷新视图
    func configure(with snapshot: GoalReview.Snapshot) {
        self.snapshot = snapshot
    }

    private func updateSnapshot() {
        guard let snapshot = snapshot else {
            colorConfig = nil
            title = nil
            amountLabel.text = nil
            amountLabel.textColor = nil
            amountLabel.backgroundColor = nil
            amountLabel.layer.borderColor = nil
            rightAccessorySize = .zero
            setNeedsLayout()
            return
        }

        let colorConfig = TPColorAccessoryConfig()
        colorConfig.color = snapshot.color ?? .primary
        colorConfig.size = Metrics.colorBarSize
        colorConfig.margins = Metrics.colorBarMargins
        self.colorConfig = colorConfig

        title = snapshot.title

        let mainColor = snapshot.amount >= 0 ? Metrics.positiveColor : Metrics.negativeColor
        let amountText = snapshot.amount > 0 ? "+\(snapshot.amount)" : "\(snapshot.amount)"
        amountLabel.text = amountText
        amountLabel.textColor = mainColor
        amountLabel.layer.borderColor = mainColor.cgColor
        amountLabel.backgroundColor = mainColor.withAlphaComponent(0.1)

        let amountSize = amountLabel.sizeThatFits(.unlimited)
        rightAccessorySize = CGSize(width: ceil(amountSize.width), height: ceil(amountSize.height))
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        amountLabel.layer.cornerRadius = amountLabel.height / 2.0
    }
}
