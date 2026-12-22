//
//  GoalDetailReviewViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情「复盘」内容视图控制器
class GoalDetailReviewViewController: GoalDetailContentViewController {

    struct Config {
        /// 添加视图按钮
        static let addViewSize = CGSize(width: 50.0, height: 50.0)
        /// 添加视图边界间距
        static let addViewMargins = UIEdgeInsets(top: 10.0, left: 0.0, bottom: 10.0, right: 20.0)
    }

    /// 添加视图
    private var addView: TPAddView?

    /// 目标复盘列表视图
    private lazy var listView: GoalReviewListView = {
        let listView = GoalReviewListView(goalPlan: interactor.goalPlan)
        listView.didSelectReview = { [weak self] review in
            self?.handleSelectReview(review)
        }
        
        return listView
    }()

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupListView()
        setupAddView()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        layoutAddView()
        layoutListView()
    }

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    // MARK: - 复盘列表

    private func setupListView() {
        view.addSubview(listView)
    }

    private func layoutListView() {
        let layoutFrame = view.safeAreaFrame()
        let insetBottom = layoutFrame.maxY - (addView?.top ?? layoutFrame.maxY)
        listView.frame = view.bounds
        listView.contentInset = UIEdgeInsets(bottom: max(insetBottom, 0.0))
    }

    // MARK: - 添加视图

    private func setupAddView() {
        let addView = TPAddView()
        addView.normalBackgroundColor = configuration.addButtonBackColor()
        addView.didClickAdd = { [weak self] _ in
            self?.handleAddReview()
        }

        self.addView = addView
        view.addSubview(addView)
    }

    private func layoutAddView() {
        let layoutFrame = view.safeAreaFrame()
        if let addView = addView {
            addView.size = Config.addViewSize
            addView.bottom = layoutFrame.maxY - Config.addViewMargins.bottom
            addView.right = layoutFrame.maxX - Config.addViewMargins.right
        }
    }

    // MARK: - Event Response

    /// 添加复盘
    private func handleAddReview() {
        guard let goalPlan = interactor.goalPlan else {
            return
        }
        
        GoalPresenter.showGoalReviewEdit(goalPlan: goalPlan.feature)
    }

    /// 选择复盘
    private func handleSelectReview(_ review: GoalReview) {
        GoalPresenter.editGoalReview(review)
    }
}
