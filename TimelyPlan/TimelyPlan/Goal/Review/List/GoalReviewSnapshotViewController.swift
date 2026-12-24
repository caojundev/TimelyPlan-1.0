//
//  GoalReviewSnapshotViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/24.
//

import Foundation
import UIKit

/// 复盘全部快照列表视图控制器
class GoalReviewSnapshotViewController: TPTableSectionsViewController {

    /// 目标复盘
    private let goalReview: GoalReview

    /// 快照区块控制器
    private lazy var snapshotSectionController: GoalReviewSnapshotSectionController = {
        let sectionController = GoalReviewSnapshotSectionController()
        /// 展示全部快照，不限制显示数量且隐藏展开/收起 Footer
        sectionController.maxVisibleCount = nil
        sectionController.snapshots = goalReview.snapshots ?? []
        return sectionController
    }()

    init(goalReview: GoalReview) {
        self.goalReview = goalReview
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.leftBarButtonItem = chevronDownCancelButtonItem
        title = resGetString("Task Snapshots")
        setupActionsBar(actions: [doneAction])
        snapshotSectionController.headerItem.title = nil
        adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        sectionControllers = [snapshotSectionController]
        reloadData()
    }

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }
}
