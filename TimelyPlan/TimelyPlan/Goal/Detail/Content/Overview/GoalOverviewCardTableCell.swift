//
//  GoalOverviewCardTableCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/16.
//

import Foundation
import UIKit

// MARK: - 单元格条目

/// 目标概览卡片单元格条目
final class GoalOverviewCardTableCellItem: TPBaseTableCellItem {

    /// 目标概览快照
    var snapshot: GoalPlanOverviewSnapshot?

    override init() {
        super.init()
        registerClass = GoalOverviewCardTableCell.self
        selectionStyle = .none
        autoResizable = true
        contentPadding = UIEdgeInsets(horizontal: 4.0, vertical: 5.0)
        setLayout(GoalOverviewCardTableCellLayout())
    }

    override func getLayout() -> TPBaseTableCellLayout {
        let layout = super.getLayout() as! GoalOverviewCardTableCellLayout
        layout.snapshot = snapshot
        return layout
    }
}

// MARK: - 单元格条目布局

private final class GoalOverviewCardTableCellLayout: TPBaseTableCellLayout {

    /// 目标概览快照
    var snapshot: GoalPlanOverviewSnapshot? {
        didSet {
            setNeedsLayout()
        }
    }

    /// 用于测量卡片高度的视图
    private let sizingView = GoalOverviewCardView()

    override func getContentHeight() -> CGFloat {
        guard let snapshot = snapshot else {
            return 0.0
        }

        let width = max(avaliableLayoutWidth(), 0.0)
        sizingView.configure(with: snapshot)
        return sizingView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height
    }
}

// MARK: - 单元格

/// 目标概览卡片单元格
final class GoalOverviewCardTableCell: TPBaseTableCell {

    /// 概览卡片视图
    private let cardView = GoalOverviewCardView()

    override var cellItem: TPBaseTableCellItem? {
        didSet {
            guard let cellItem = cellItem as? GoalOverviewCardTableCellItem else {
                return
            }

            cardView.isHidden = cellItem.snapshot == nil
            if let snapshot = cellItem.snapshot {
                cardView.configure(with: snapshot)
            }
            setNeedsLayout()
        }
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        contentView.addSubview(cardView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        cardView.frame = availableLayoutFrame()
    }
}
