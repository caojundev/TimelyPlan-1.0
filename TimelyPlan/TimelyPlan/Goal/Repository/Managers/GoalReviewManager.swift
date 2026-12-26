//
//  GoalReviewManager.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import CoreData

/// 目标复盘管理器：负责目标复盘的创建、获取、更新与删除
class GoalReviewManager {
    
    /// 目标复盘处理更新器
    let updater = GoalReviewProcessorUpdater()
    
    /// 默认上下文对象
    var context: NSManagedObjectContext {
        return .defaultContext
    }
    
    // MARK: - 获取目标复盘
    /// 同步获取特定标识的目标复盘
    func getGoalReview(withIdentifier identifier: String) -> GoalReview? {
        guard let content = CDGoalReview.getGoalReview(withIdentifier: identifier) else {
            return nil
        }
        
        return GoalReview(content: content)
    }
    
    /// 同步获取指定目标计划的复盘数目
    /// - Parameter goalPlan: 所属目标计划
    /// - Returns: 复盘数目（查询失败时为 0）
    func getNumberOfGoalReviews(for goalPlan: GoalPlan) -> Int {
        return CDGoalReview.getNumberOfGoalReviews(for: goalPlan)
    }
    
    /// 异步获取目标复盘
    /// - Parameters:
    ///   - goalPlan: 所属目标计划，nil 表示不限制
    ///   - fromDate: 复盘日期下界（含）
    ///   - toDate: 复盘日期上界（含）
    ///   - completion: 完成回调
    func fetchGoalReviews(for goalPlan: GoalPlan? = nil,
                          fromDate: Date? = nil,
                          toDate: Date? = nil,
                          completion: @escaping ([GoalReview]?) -> Void) {
        CDGoalReview.fetchGoalReviews(for: goalPlan,
                                      fromDate: fromDate,
                                      toDate: toDate) { results in
            completion(results?.toGoalReviews)
        }
    }
    
    /// 异步获取按复盘日分组的目标复盘
    /// - Parameters:
    ///   - goalPlan: 所属目标计划，nil 表示不限制
    ///   - fromDate: 复盘日期下界（含）
    ///   - toDate: 复盘日期上界（含）
    ///   - completion: 完成回调，按复盘日倒序分组
    func fetchGoalReviewDayGroups(for goalPlan: GoalPlan? = nil,
                                  fromDate: Date? = nil,
                                  toDate: Date? = nil,
                                  completion: @escaping ([GoalReviewDayGroup]?) -> Void) {
        CDGoalReview.fetchGoalReviews(for: goalPlan,
                                      fromDate: fromDate,
                                      toDate: toDate) { results in
            completion(results?.toGroupedGoalReviews)
        }
    }
    
    // MARK: - 处理目标复盘
    /// 创建目标复盘
    @discardableResult
    func createGoalReview(with editingReview: GoalEditingReview) -> GoalReview? {
        let content = CDGoalReview.newGoalReview(with: editingReview)
        
        let goalReview = GoalReview(content: content)
        updater.didCreateGoalReview(goalReview)
        HandyRecord.updateChangeCount()
        return goalReview
    }
    
    /// 使用编辑模型整体更新目标复盘
    @discardableResult
    func updateGoalReview(_ goalReview: GoalReview,
                          with editingReview: GoalEditingReview) -> GoalReview? {
        guard !goalReview.isSameReview(as: editingReview),
              let content = CDGoalReview.getGoalReview(withIdentifier: goalReview.identifier) else {
            return nil
        }
        
        /// 更新前记录旧内容，用于生成改变内容
        let oldEditingReview = goalReview.editingReview
        content.update(with: editingReview)
        
        let updatedGoalReview = GoalReview(content: content)
        let change: GoalReviewChange = .content(oldValue: oldEditingReview,
                                                newValue: editingReview)
        updater.didUpdateGoalReview(updatedGoalReview, with: change)
        HandyRecord.updateChangeCount()
        return updatedGoalReview
    }
    
    /// 删除目标复盘
    @discardableResult
    func deleteGoalReview(_ goalReview: GoalReview) -> Bool {
        guard let content = CDGoalReview.getGoalReview(withIdentifier: goalReview.identifier) else {
            return false
        }
        
        context.delete(content)
        
        /// 先同步落库再通知，保证删除后基于关系谓词的查询立即生效
        HandyRecord.saveSynchronously()
        
        updater.didDeleteGoalReview(goalReview)
        return true
    }
}
