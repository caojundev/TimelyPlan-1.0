//
//  GoalDetailReviewViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情「复盘」内容视图控制器（占位调试）
class GoalDetailReviewViewController: GoalDetailContentViewController {

    struct Config {
        /// 添加视图按钮
        static let addViewSize = CGSize(width: 50.0, height: 50.0)
        /// 添加视图边界间距
        static let addViewMargins = UIEdgeInsets(top: 10.0, left: 0.0, bottom: 10.0, right: 20.0)
    }

    /// 添加视图
    private var addView: TPAddView?

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAddView()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        layoutAddView()
    }

    override var themeBackgroundColor: UIColor? {
        /// 调试背景色，便于区分选项卡
        return .systemOrange.withAlphaComponent(0.2)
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
        GoalPresenter.showGoalReviewEdit()
    }
}
