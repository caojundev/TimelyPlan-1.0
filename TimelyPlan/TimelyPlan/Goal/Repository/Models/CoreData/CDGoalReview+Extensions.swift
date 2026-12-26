//
//  CDGoalReview+Extensions.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation
import CoreData

// MARK: - 创建与更新复盘
extension CDGoalReview {
    
    /// 根据编辑复盘创建新复盘
    /// - Parameter editingReview: 编辑复盘
    /// - Returns: 新创建的 CoreData 复盘对象
    static func newGoalReview(with editingReview: GoalEditingReview) -> CDGoalReview {
        let review = CDGoalReview.createEntity(in: .defaultContext)
        review.identifier = UUID().uuidString /// 新创建复盘设置稳定标识
        review.creationDate = editingReview.creationDate ?? .now
        review.reviewDate = editingReview.reviewDate
        review.reviewDay = (review.reviewDate ?? review.creationDate)?.dayIntegerKey ?? 0
        review.update(with: editingReview)
        return review
    }
    
    /// 使用编辑复盘更新复盘内容
    func update(with editingReview: GoalEditingReview) {
        self.focusDuration = Int64(editingReview.focusDuration)
        self.diagnosis = Int16(editingReview.diagnosis.rawValue)
        self.state = Int16(editingReview.state)
        self.summary = editingReview.summary
        self.snapshotsJSON = editingReview.snapshots?.jsonString()
        
        /// 所属目标计划（收件箱或 nil 表示不归属任何目标计划）
        updateGoalPlan(editingReview.goalPlan)
    }
    
    /// 应用所属目标计划
    /// - Parameter feature: 目标计划特征，nil 或收件箱表示不归属任何目标计划
    func updateGoalPlan(_ feature: GoalPlanFeature?) {
        let targetIdentifier: String?
        if let feature = feature, !feature.isInbox {
            targetIdentifier = feature.identifier
        } else {
            targetIdentifier = nil
        }
        
        guard self.goalPlan?.identifier != targetIdentifier else {
            return
        }
        
        if let targetIdentifier = targetIdentifier,
           let cdGoalPlan = CDGoalPlan.getGoalPlan(withIdentifier: targetIdentifier) {
            self.goalPlan?.removeFromReviews(self)
            cdGoalPlan.addToReviews(self)
        } else {
            self.goalPlan = nil
        }
    }
}

// MARK: - 获取复盘
extension CDGoalReview {
    
    // MARK: - Predicate
    /// 目标计划条件
    static func reviewCondition(for goalPlan: GoalPlan?) -> PredicateCondition? {
        guard let goalPlan = goalPlan else {
            return nil
        }
        
        return (GoalReviewKey.goalPlanIdentifier, .equal(goalPlan.identifier))
    }
    
    /// 复盘日条件
    static func reviewCondition(forDay day: DayIntegerKey) -> PredicateCondition {
        return (GoalReviewKey.reviewDay, .equal(day))
    }
    
    /// 复盘查询条件（目标计划 + 复盘日区间，日期区间转为日键比较）
    static func reviewConditions(for goalPlan: GoalPlan? = nil,
                                 fromDate: Date? = nil,
                                 toDate: Date? = nil) -> [PredicateCondition] {
        var conditions = [PredicateCondition]()
        if let condition = reviewCondition(for: goalPlan) {
            conditions.append(condition)
        }
        
        switch (fromDate, toDate) {
        case let (fromDate?, toDate?):
            conditions.append((GoalReviewKey.reviewDay,
                               .between(fromDate.dayIntegerKey, toDate.dayIntegerKey)))
        case let (fromDate?, nil):
            conditions.append((GoalReviewKey.reviewDay,
                               .greaterThanOrEqual(fromDate.dayIntegerKey)))
        case let (nil, toDate?):
            conditions.append((GoalReviewKey.reviewDay,
                               .lessThanOrEqual(toDate.dayIntegerKey)))
        case (nil, nil):
            break
        }
        
        return conditions
    }
    
    /// 复盘排序条件：复盘日降序，同日按复盘日期、创建日期降序保持稳定
    static var reviewSortTerms: [SortTerm] {
        return [(GoalReviewKey.reviewDay, false),
                (GoalReviewKey.reviewDate, false),
                (GoalReviewKey.creationDate, false)]
    }
    
    /// 复盘查询谓词（无条件时返回恒真谓词，保证排序查询可用）
    static func reviewPredicate(for goalPlan: GoalPlan? = nil,
                                fromDate: Date? = nil,
                                toDate: Date? = nil) -> NSPredicate {
        let conditions = reviewConditions(for: goalPlan, fromDate: fromDate, toDate: toDate)
        guard conditions.count > 0 else {
            return NSPredicate(value: true)
        }
        
        return conditions.andPredicate()
    }
    
    // MARK: - 同步获取
    /// 根据标识获取单条复盘
    static func getGoalReview(withIdentifier identifier: String) -> CDGoalReview? {
        return getItem(with: identifier)
    }
    
    /// 同步获取指定目标计划的复盘数目
    /// - Parameter goalPlan: 所属目标计划
    /// - Returns: 复盘数目（查询失败时为 0）
    static func getNumberOfGoalReviews(for goalPlan: GoalPlan) -> Int {
        let predicate = reviewPredicate(for: goalPlan)
        return countOfEntries(with: predicate, in: .defaultContext)
    }
    
    // MARK: - 异步获取
    /// 异步获取复盘
    /// - Parameters:
    ///   - goalPlan: 所属目标计划，nil 表示不限制
    ///   - fromDate: 复盘日期下界（含）
    ///   - toDate: 复盘日期上界（含）
    ///   - completion: 完成回调
    static func fetchGoalReviews(for goalPlan: GoalPlan? = nil,
                                 fromDate: Date? = nil,
                                 toDate: Date? = nil,
                                 completion: @escaping ([CDGoalReview]?) -> Void) {
        let predicate = reviewPredicate(for: goalPlan, fromDate: fromDate, toDate: toDate)
        fetchAll(matching: predicate,
                 sortTerms: reviewSortTerms) { results in
            completion(results as? [CDGoalReview])
        }
    }
}

// MARK: - 删除复盘
extension CDGoalReview {
    
    /// 删除指定复盘
    @discardableResult
    static func deleteGoalReviews(_ reviews: [CDGoalReview]) -> Bool {
        guard reviews.count > 0 else {
            return false
        }
        
        NSManagedObjectContext.defaultContext.deleteObjects(reviews)
        return true
    }
    
    /// 根据标识删除单条复盘
    @discardableResult
    static func deleteGoalReview(withIdentifier identifier: String) -> Bool {
        guard let review = getGoalReview(withIdentifier: identifier) else {
            return false
        }
        
        return deleteGoalReviews([review])
    }
}

extension Array where Element == CDGoalReview {
    
    /// 转换成目标复盘模型数组
    var toGoalReviews: [GoalReview] {
        return self.map { GoalReview(content: $0) }
    }
    
    /// 按复盘日分组并转换为目标复盘模型
    /// - Note: 依赖数组已按 `reviewDay` 有序排列（查询排序保证），顺序扫描即可完成分组
    var toGroupedGoalReviews: [GoalReviewDayGroup] {
        var groups = [GoalReviewDayGroup]()
        for content in self {
            let review = GoalReview(content: content)
            if let last = groups.last, last.day == content.reviewDay {
                groups[groups.count - 1].reviews.append(review)
            } else {
                groups.append(GoalReviewDayGroup(day: content.reviewDay, reviews: [review]))
            }
        }
        
        return groups
    }
}
