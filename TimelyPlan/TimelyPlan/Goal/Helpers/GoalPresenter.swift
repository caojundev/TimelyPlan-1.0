//
//  GoalPresenter.swift
//  TimelyPlan
//
//  Created by caojun on 2026/8/31.
//

import Foundation
import UIKit

class GoalPresenter {
    
    /// 创建新目标
    static func createNewGoalPlan(_ goalPlan: GoalEditingPlan? = nil) {
        let vc = GoalPlanEditViewController(goalPlan: goalPlan)
        vc.didEndEditing = { editingPlan in
            GoalRepository.createGoalPlan(with: editingPlan)
        }

        vc.showAsNavigationRoot()
    }
    
    /// 编辑目标
    static func editGoalPlan(_ goalPlan: GoalPlan) {
        let vc = GoalPlanEditViewController(goalPlan: goalPlan.editingPlan)
        vc.didEndEditing = { editingPlan in
            GoalRepository.updateGoalPlan(goalPlan, with: editingPlan)
        }

        vc.showAsNavigationRoot()
    }
    
    /// 显示设置
    static func showSetting() {
        let vc = GoalSettingViewController()
        vc.showAsNavigationRoot()
    }
    
    /// 显示目标计划时间线
    static func showTimeline(for configuration: GoalListConfiguration) {
        let vc = GoalTimelineViewController(configuration: configuration)
        vc.showAsNavigationRoot()
    }
    
    /// 显示已归档目标计划
    static func showArchived() {
        let vc = GoalArchivedViewController()
        vc.showAsNavigationRoot()
    }
    
    /// 显示已归档目标计划详情
    static func showArchivedGoalDetail(_ goalPlan: GoalPlan) {
        
    }
    
    /// 创建新目标任务
    static func createNewGoalTask(in goalPlan: GoalPlan,
                                  editingTask: GoalEditingTask? = nil) {
        let vc = GoalTaskEditViewController(goalTask: editingTask,
                                            goalPlan: goalPlan.feature,
                                            editType: .create)
        vc.didEndEditing = { editingTask in
            GoalRepository.createGoalTask(with: editingTask)
        }

        vc.showAsNavigationRoot()
    }
    
    /// 创建收件箱目标任务（不归属任何目标计划）
    static func createNewInboxGoalTask(editingTask: GoalEditingTask? = nil) {
        let vc = GoalTaskEditViewController(goalTask: editingTask,
                                            goalPlan: .inboxFeature,
                                            editType: .create)
        vc.didEndEditing = { editingTask in
            GoalRepository.createGoalTask(with: editingTask)
        }

        vc.showAsNavigationRoot()
    }
    
    /// 编辑目标任务
    static func editGoalTask(_ goalTask: GoalTask) {
        let vc = GoalTaskEditViewController(goalTask: goalTask.editingTask)
        vc.didEndEditing = { editingTask in
            GoalRepository.updateGoalTask(goalTask, with: editingTask)
        }

        vc.showAsNavigationRoot()
    }
    
    /// 显示目标计划专注统计
    static func showFocusStats(for goalPlan: GoalPlan) {
        TPLoadingIndicator.showLoading(resGetString("Loading......"))
        GoalRepository.fetchGoalTasks(of: goalPlan) { tasks in
            TPLoadingIndicator.hideLoading()

            let tasks = (tasks ?? []).map { $0 as TaskRepresentable }
            let vc = GoalPlanFocusStatsViewController(goalPlan: goalPlan, tasks: tasks)
            vc.showAsNavigationRoot()
        }
    }

    /// 显示统计
    static func showStats(for task: GoalTask, date: Date = .now) {
        let vc = GoalStatsMainViewController(task: task, type: .month, date: date)
        vc.showAsNavigationRoot()
    }
    
    /// 显示任务操作视图控制器
    static func showActionViewController(for task: GoalTask) {
        let vc = GoalTaskActionViewController(task: task)
        let navController = UINavigationController(rootViewController: vc)
        if let sheet = navController.sheetPresentationController {
            sheet.prefersGrabberVisible = true
            sheet.detents = [.medium(), .large()]
            sheet.prefersScrollingExpandsWhenScrolledToEdge = true
        }
        
        navController.show()
    }

    // MARK: - 复盘

    /// 显示复盘编辑
    /// - Parameter goalPlan: 新复盘所属目标计划
    static func createGoalReview(for goalPlan: GoalPlan) {
        TPLoadingIndicator.showLoading(resGetString("Loading......"))
        GoalReviewInfoFetcher.fetchInfo(for: goalPlan) { info in
            TPLoadingIndicator.hideLoading()

            let editingReview = info.makeEditingReview(goalPlan: goalPlan.feature)
            let vc = GoalReviewEditViewController(review: editingReview, editType: .create)
            vc.didEndEditing = { editingReview in
                GoalRepository.createGoalReview(with: editingReview)
            }
            vc.showAsNavigationRoot()
        }
    }

    /// 编辑复盘
    static func editGoalReview(_ goalReview: GoalReview) {
        let vc = GoalReviewEditViewController(review: goalReview.editingReview)
        vc.didEndEditing = { editingReview in
            GoalRepository.updateGoalReview(goalReview, with: editingReview)
        }
        vc.showAsNavigationRoot()
    }

    /// 显示复盘全部快照列表
    static func showGoalReviewSnapshots(_ goalReview: GoalReview) {
        let vc = GoalReviewSnapshotViewController(goalReview: goalReview)
        let navController = UINavigationController(rootViewController: vc)
        if let sheet = navController.sheetPresentationController {
            sheet.prefersGrabberVisible = true
            sheet.detents = [.medium(), .large()]
            sheet.prefersScrollingExpandsWhenScrolledToEdge = true
        }

        navController.show()
    }
}
