//
//  GoalReviewMenuProcessor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/23.
//

import Foundation

/// 目标复盘操作菜单处理器
class GoalReviewMenuProcessor {

    func performMenuAction(_ type: GoalReviewMenuType, for goalReview: GoalReview) {
        switch type {
        case .edit:
            GoalPresenter.editGoalReview(goalReview)
        case .delete:
            deleteGoalReview(goalReview)
        }
    }

    /// 弹窗确认删除复盘
    func deleteGoalReview(_ goalReview: GoalReview) {
        let deleteAction = TPAlertAction(type: .destructive,
                                         title: resGetString("Delete")) { action in
            GoalRepository.deleteGoalReview(goalReview)
        }

        let cancelAction = TPAlertAction(type: .cancel,
                                         title: resGetString("Cancel"))

        let alertController = TPAlertController(title: resGetString("Delete Goal Review"),
                                                message: resGetString("This record will be permanently deleted."),
                                                actions: [cancelAction, deleteAction])
        alertController.show()
    }
}
