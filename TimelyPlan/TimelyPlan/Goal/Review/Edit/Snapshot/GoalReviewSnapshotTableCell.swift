//
//  GoalReviewSnapshotTableCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/21.
//

import Foundation
import UIKit

// MARK: - 单元格条目

/// 复盘快照单元格条目
final class GoalReviewSnapshotTableCellItem: TPBaseTableCellItem {

    /// 快照
    var snapshot: GoalReview.Snapshot?

    override init() {
        super.init()
        registerClass = GoalReviewSnapshotTableCell.self
        selectionStyle = .none
        height = 44.0
        contentPadding = UIEdgeInsets(horizontal: 4.0, vertical: 0.0)
    }

    convenience init(snapshot: GoalReview.Snapshot) {
        self.init()
        self.snapshot = snapshot
    }
}

// MARK: - 单元格

/// 复盘快照单元格
final class GoalReviewSnapshotTableCell: TPBaseTableCell {

    /// 快照视图
    private let snapshotView = GoalReviewSnapshotView()

    override var cellItem: TPBaseTableCellItem? {
        didSet {
            guard let cellItem = cellItem as? GoalReviewSnapshotTableCellItem else {
                return
            }

            snapshotView.snapshot = cellItem.snapshot
        }
    }

    override func setupContentSubviews() {
        super.setupContentSubviews()
        contentView.addSubview(snapshotView)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        snapshotView.frame = availableLayoutFrame()
    }
}
