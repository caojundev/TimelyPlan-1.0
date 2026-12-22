//
//  GoalReviewProcessorUpdater.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation

/// 目标复盘处理器代理
protocol GoalReviewProcessorDelegate: AnyObject {
    
    /// 远程目标复盘改变
    func didChangeRemoteGoalReview(with results: EntityChangeResults<GoalReview>?)
    
    /// 创建目标复盘
    func didCreateGoalReview(_ goalReview: GoalReview)
    
    /// 更新目标复盘
    func didUpdateGoalReview(_ goalReview: GoalReview, with change: GoalReviewChange)
    
    /// 删除目标复盘
    func didDeleteGoalReview(_ goalReview: GoalReview)
}

extension GoalReviewProcessorDelegate {
    
    func didChangeRemoteGoalReview(with results: EntityChangeResults<GoalReview>?) {}
    
    func didCreateGoalReview(_ goalReview: GoalReview) {}
    
    func didUpdateGoalReview(_ goalReview: GoalReview, with change: GoalReviewChange) {}
    
    func didDeleteGoalReview(_ goalReview: GoalReview) {}
}

class GoalReviewProcessorUpdater: NSObject,
                                  GoalReviewProcessorDelegate {
    
    func didChangeRemoteGoalReview(with results: EntityChangeResults<GoalReview>?) {
        notifyDelegates { (delegate: GoalReviewProcessorDelegate) in
            delegate.didChangeRemoteGoalReview(with: results)
        }
    }
    
    func didCreateGoalReview(_ goalReview: GoalReview) {
        notifyDelegates { (delegate: GoalReviewProcessorDelegate) in
            delegate.didCreateGoalReview(goalReview)
        }
    }
    
    func didUpdateGoalReview(_ goalReview: GoalReview, with change: GoalReviewChange) {
        notifyDelegates { (delegate: GoalReviewProcessorDelegate) in
            delegate.didUpdateGoalReview(goalReview, with: change)
        }
    }
    
    func didDeleteGoalReview(_ goalReview: GoalReview) {
        notifyDelegates { (delegate: GoalReviewProcessorDelegate) in
            delegate.didDeleteGoalReview(goalReview)
        }
    }
}
