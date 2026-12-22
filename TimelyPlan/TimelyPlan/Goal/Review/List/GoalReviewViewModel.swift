//
//  GoalReviewViewModel.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/22.
//

import Foundation

/// 目标复盘列表变更
enum GoalReviewListChange {
    
    /// 创建目标复盘
    case create(GoalReview)
    
    /// 更新目标复盘
    case update(GoalReview, GoalReviewChange?)
    
    /// 删除目标复盘
    case delete(GoalReview)
}

/// 目标复盘列表 ViewModel
///
/// 负责获取目标复盘并按复盘日分组，同时监听复盘数据变化自动刷新列表。
class GoalReviewViewModel: GoalReviewProcessorDelegate {
    
    /// 所属目标计划（nil 表示不限制目标计划）
    private(set) var goalPlan: GoalPlan?
    
    /// 按复盘日分组后的数据
    private(set) var dayGroups: [GoalReviewDayGroup]?
    
    /// 目标复盘数据改变
    var goalReviewsDidChange: ((GoalReviewListChange?) -> Void)?
    
    /// 加载状态
    private(set) var state: TPListLoadingState = .initialLoading {
        didSet {
            self.placeholderProvider.state = state
        }
    }
    
    /// 是否需要重新加载数据
    private var needsRefresh = true
    
    /// 请求管理，避免过期请求覆盖数据
    private let requestManager = TPRequestManager()
    
    /// 占位视图提供者
    var placeholderProvider = TPLoadableListPlaceholderProvider()
    
    // MARK: - Initialization
    
    init(goalPlan: GoalPlan? = nil) {
        self.goalPlan = goalPlan
        self.placeholderProvider.state = self.state
        self.placeholderProvider.emptyImage = resGetImage("goal_placeholder_80")
        self.placeholderProvider.emptyTitle = resGetString("No Review")
        GoalRepository.addUpdater(self, for: [.review])
    }
    
    deinit {
        GoalRepository.removeUpdater(self)
    }
    
    // MARK: - Public Methods
    
    /// 标记需要重新加载数据
    func setNeedsRefresh(_ refresh: Bool = true) {
        self.needsRefresh = refresh
    }
    
    /// 更新所属目标计划并重新加载
    func updateGoalPlan(_ goalPlan: GoalPlan?) {
        guard goalPlan?.identifier != self.goalPlan?.identifier else {
            return
        }
        
        self.goalPlan = goalPlan
        setNeedsRefresh()
        loadGoalReviews()
    }
    
    // MARK: - 加载数据
    
    /// 加载目标复盘
    /// - Parameters:
    ///   - change: 本次数据变更（用于滚动定位等场景）
    ///   - completion: 完成回调
    func loadGoalReviews(with change: GoalReviewListChange? = nil,
                         completion: (() -> Void)? = nil) {
        let requestID = requestManager.executeRequest()
        loadGoalReviewsIfNeeded { [weak self] dayGroups in
            guard let self = self, self.requestManager.shouldProceed(with: requestID) else {
                completion?()
                return
            }
            
            self.dayGroups = dayGroups
            self.needsRefresh = false
            self.state = .loaded
            self.goalReviewsDidChange?(change)
            completion?()
        }
    }
    
    private func loadGoalReviewsIfNeeded(completion: @escaping ([GoalReviewDayGroup]?) -> Void) {
        guard self.needsRefresh else {
            completion(self.dayGroups)
            return
        }
        
        fetchGoalReviews(completion: completion)
    }
    
    /// 获取按复盘日分组的目标复盘
    func fetchGoalReviews(completion: @escaping ([GoalReviewDayGroup]?) -> Void) {
        GoalRepository.fetchGoalReviewDayGroups(for: goalPlan, completion: completion)
    }
}

// MARK: - GoalReviewProcessorDelegate
extension GoalReviewViewModel {
    
    func didChangeRemoteGoalReview(with results: EntityChangeResults<GoalReview>?) {
        setNeedsRefresh()
        loadGoalReviews()
    }
    
    func didCreateGoalReview(_ goalReview: GoalReview) {
        setNeedsRefresh()
        loadGoalReviews(with: .create(goalReview))
    }
    
    func didUpdateGoalReview(_ goalReview: GoalReview, with change: GoalReviewChange) {
        setNeedsRefresh()
        loadGoalReviews(with: .update(goalReview, change))
    }
    
    func didDeleteGoalReview(_ goalReview: GoalReview) {
        setNeedsRefresh()
        loadGoalReviews(with: .delete(goalReview))
    }
}
