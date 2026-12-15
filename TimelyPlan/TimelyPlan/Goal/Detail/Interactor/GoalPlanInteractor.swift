//
//  GoalPlanInteractor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/9/1.
//

import Foundation

enum GoalPlanTaskChange {
    case create(GoalTask)
    case update(GoalTask, GoalTaskChange)
}

/// 目标计划交互器观察者
protocol GoalPlanInteractorObserver: AnyObject {
    /// 目标信息改变
    func goalPlanInteractorDidChangeGoalInfo(_ interactor: GoalPlanInteractor)

    /// 目标任务分组改变
    func goalPlanInteractor(_ interactor: GoalPlanInteractor, didChangeGroups change: GoalPlanTaskChange?)
}

extension GoalPlanInteractorObserver {
    func goalPlanInteractorDidChangeGoalInfo(_ interactor: GoalPlanInteractor) {}

    func goalPlanInteractor(_ interactor: GoalPlanInteractor, didChangeGroups change: GoalPlanTaskChange?) {}
}

class GoalPlanInteractor {

    /// 观察者集合（弱引用，无需手动移除）
    private let observers = TPWeakDelegateCollection()

    /// 当前分组数组
    var groups: [GoalTaskGroup]?

    var sort: TodoSort {
        return planOptionState.validatedSort(for: configuration)
    }
    
    private(set) var tasks: [GoalTask]?
    
    private(set) var planOptionState: GoalPlanOptionState
    
    /// 是否需要刷新任务
    private var needsRefresh = true

    private let requestManager = TPRequestManager()
    
    /// 占位视图
    private(set) var placeholderProvider = TPLoadableListPlaceholderProvider()
        
    /// 加载状态
    private(set) var loadingState: TPListLoadingState = .initialLoading {
        didSet {
            placeholderProvider.state = loadingState
        }
    }
    
    /// 列表配置
    let configuration: GoalListConfiguration
    
    /// 所属目标计划（收件箱配置下为 nil）
    var goalPlan: GoalPlan? {
        return (configuration as? GoalPlanConfiguration)?.goalPlan
    }
    
    init(configuration: GoalListConfiguration) {
        self.configuration = configuration
        self.planOptionState = GoalState.shared.planOptionState(for: configuration) ?? GoalPlanOptionState()
        self.placeholderProvider.emptyImage = resGetImage("goal_placeholder_80")
        self.placeholderProvider.emptyTitle = resGetString("No Goal")
        self.placeholderProvider.state = self.loadingState
        GoalRepository.addUpdater(self)
    }

    deinit {
        GoalRepository.removeUpdater(self)
    }

    // MARK: - 观察者

    /// 添加观察者
    func addObserver(_ observer: GoalPlanInteractorObserver) {
        observers.addDelegate(observer)
    }

    /// 移除观察者
    func removeObserver(_ observer: GoalPlanInteractorObserver) {
        observers.removeDelegate(observer)
    }

    private func notifyGoalInfoChanged() {
        observers.notifyDelegates { (observer: GoalPlanInteractorObserver) in
            observer.goalPlanInteractorDidChangeGoalInfo(self)
        }
    }

    private func notifyGroupsChanged(_ change: GoalPlanTaskChange?) {
        observers.notifyDelegates { (observer: GoalPlanInteractorObserver) in
            observer.goalPlanInteractor(self, didChangeGroups: change)
        }
    }

    func resetLoadingState() {
        self.loadingState = .initialLoading
    }
    
    func setNeedsRefresh() {
        self.needsRefresh = true
    }
    
    /// 标题
    func title() -> TextRepresentable? {
        let feature = configuration.feature
        if let iconName = configuration.iconName,
           let image = resGetImage(iconName) {
            let color = feature.color
            let title: ASAttributedString
            title = .string(image: image,
                            imageSize: .size(5),
                            imageColor: color,
                            trailingText: feature.displayName,
                            separator: " ")
            return title
        }
        
        return feature.displayName
    }
    
    /// 选项菜单管理器
    func planOptionConfig() -> GoalPlanOptionConfig? {
        let state = planOptionState
        return GoalPlanOptionConfig.config(with: state, configuration: configuration)
    }
    
    // MARK: -
    var groupType: GoalTaskGroupType {
        let groupType = planOptionState.validatedGroupType(for: configuration)
        return groupType
    }
    
    func loadGroups(with change: GoalPlanTaskChange? = nil) {
        self.loadingState = .loading
        let requestID = requestManager.executeRequest()
        let groupType = self.groupType
        let sort = self.sort
        let change = change
        loadTasksIfNeeded { tasks in
            guard self.requestManager.shouldProceed(with: requestID) else {
                return
            }

            DispatchQueue.global(qos: .userInitiated).async {
                let groups = self.groups(for: tasks, groupType: groupType, sort: sort)
                DispatchQueue.main.async {
                    guard self.requestManager.shouldProceed(with: requestID) else {
                        return
                    }
                    
                    self.tasks = tasks
                    self.groups = groups
                    self.needsRefresh = false
                    self.loadingState = .loaded
                    self.notifyGroupsChanged(change)
                }
            }
        }
    }
    
    private func loadTasksIfNeeded(completion: @escaping ([GoalTask]?) -> Void) {
        guard self.needsRefresh else {
            completion(self.tasks)
            return
        }
        
        fetchTasks(completion: completion)
    }
    
    /// 获取任务方法
    func fetchTasks(completion: @escaping ([GoalTask]?) -> Void) {
        configuration.fetchTasks(completion: completion)
    }
    
    /// 将任务根据分组类型和排序方式分组
    func groups(for tasks: [GoalTask]?, groupType: GoalTaskGroupType, sort: TodoSort) -> [GoalTaskGroup]? {
        return GoalPlanInteractor.groups(for: tasks, groupType: groupType, sort: sort)
    }
    
    func planOptionStateDidChange() {
        GoalState.shared.setPlanOptionSate(planOptionState, for: configuration)
    }

    // MARK: - 菜单操作
    func setGroupType(_ groupType: GoalTaskGroupType) {
        let groupType = configuration.validatedGroupType(groupType)
        guard planOptionState.groupType != groupType else {
            return
        }
        
        planOptionState.groupType = groupType
        planOptionStateDidChange()
        loadGroups()
    }
    
    func setSortType(_ sortType: TodoSortType) {
        var sort = planOptionState.validatedSort(for: configuration)
        sort.type = sortType
        setSort(sort)
    }
    
    func setSortOrder(_ sortOrder: TodoSortOrder) {
        var sort = planOptionState.validatedSort(for: configuration)
        sort.order = sortOrder
        setSort(sort)
    }
    
    private func setSort(_ sort: TodoSort) {
        let sort = configuration.validatedSort(sort)
        guard planOptionState.sort != sort else {
            return
        }
        
        planOptionState.sort = sort
        planOptionStateDidChange()
        loadGroups()
    }
}

extension GoalPlanInteractor: GoalTaskProcessorDelegate {
    
    func didChangeRemoteGoalTask(with results: EntityChangeResults<GoalTask>?) {
        setNeedsRefresh()
        loadGroups()
    }
      
    func didCreateGoalTask(_ goalTask: GoalTask) {
        setNeedsRefresh()
        loadGroups(with: .create(goalTask))
    }
    
    func didUpdateGoalTask(_ goalTask: GoalTask, with change: GoalTaskChange) {
        setNeedsRefresh()
        loadGroups(with: .update(goalTask, change))
    }
    
    func didUpdateGoalTasks(with changeInfos: [GoalTaskChangeInfo]) {
        setNeedsRefresh()
        loadGroups()
    }
    
    func didDeleteGoalTasks(_ goalTasks: [GoalTask]) {
        setNeedsRefresh()
        loadGroups()
    }
}

extension GoalPlanInteractor: GoalPlanProcessorDelegate {
    
    func didChangeRemoteGoalPlan(with results: EntityChangeResults<GoalPlan>?) {
        guard let configuration = configuration as? GoalPlanConfiguration,
              let goalPlan = GoalRepository.getGoalPlan(withIdentifier: configuration.identifier) else {
            return
        }
        
        configuration.updateGoalPlan(goalPlan)
        notifyGoalInfoChanged()
    }
    
    func didUpdateGoalPlan(_ goalPlan: GoalPlan, with change: GoalPlanChange) {
        guard let configuration = configuration as? GoalPlanConfiguration,
              goalPlan.identifier == configuration.identifier,
              let goalPlan = GoalRepository.getGoalPlan(withIdentifier: goalPlan.identifier) else {
            return
        }
        
        configuration.updateGoalPlan(goalPlan)
        notifyGoalInfoChanged()
    }
}

extension GoalPlanInteractor {
    
    static func groups(for tasks: [GoalTask]?, groupType: GoalTaskGroupType, sort: TodoSort) -> [GoalTaskGroup]? {
        guard let tasks = tasks, tasks.count > 0 else {
            return nil
        }

        let orderedTasks = sortedTasks(tasks, sort: sort)
        let groups = groupTasks(orderedTasks, groupType: groupType)
        return groups
    }
    
    /// 任务排序
    static func sortedTasks(_ tasks: [GoalTask], sort: TodoSort) -> [GoalTask] {
        let sortDescriptors = sortDescriptors(for: sort)
        return tasks.sorted(using: sortDescriptors)
    }
    
    static func sortDescriptors(for sort: TodoSort) -> [SortDescriptor<GoalTask>] {
        var results = [SortDescriptor<GoalTask>]()
        if sort.type != .manually {
            let completedSortDescriptor = SortDescriptor(\GoalTask.isCompleted, order: .forward)
            results.append(completedSortDescriptor)
        }
        
        results.append(sort.goalTaskSortDescriptor)
        
        /// 辅助排序
        let types: [TodoSortType] = [.manually, .startDate, .dueDate]
        guard types.contains(sort.type) else {
            return results
        }
        
        /// 以创建日期辅助排序
        let creationDateSort = TodoSort(type: .creationDate, order: .ascending)
        results.append(creationDateSort.goalTaskSortDescriptor)
        return results
    }
    
    /// 任务分组
    static func groupTasks(_ tasks: [GoalTask]?, groupType: GoalTaskGroupType) -> [GoalTaskGroup]? {
        guard let tasks = tasks, tasks.count > 0 else {
            return nil
        }

        switch groupType {
        case .none:
            return tasks.noneClassifiedTaskGroups()
        case .default:
            return tasks.statusClassifiedTaskGroups()
        case .targetStatus:
            return tasks.achievedClassifiedTaskGroups()
        case .weight:
            return tasks.weightClassifiedTaskGroups()
        }
    }
}
