//
//  GoalDetailTasksViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情「任务」内容视图控制器
///
/// 负责目标任务列表、添加按钮、时间线入口及任务排序等任务相关逻辑。
class GoalDetailTasksViewController: GoalDetailContentViewController,
                                     GoalTaskListViewDelegate,
                                     GoalPlanInteractorObserver {

    struct Config {
        /// 添加视图按钮
        static let addViewSize = CGSize(width: 50.0, height: 50.0)
        /// 添加视图边界间距
        static let addViewMargins = UIEdgeInsets(top: 10.0, left: 0.0, bottom: 10.0, right: 20.0)
        /// 时间线按钮尺寸
        static let timelineViewSize = CGSize(width: 50.0, height: 50.0)
        /// 时间线按钮边界间距
        static let timelineViewMargins = UIEdgeInsets(top: 10.0, left: 20.0, bottom: 10.0, right: 0.0)
    }

    /// 添加视图
    private var addView: TPAddView?

    /// 时间线按钮
    private lazy var timelineButton: TPImageButton = {
        let button = TPImageButton()
        button.normalImage = resGetImage("gantt_timeline_24")
        button.cornerRadius = .greatestFiniteMagnitude
        button.borderWidth = 1.0
        button.imageSize = .mini
        button.normalBackgroundColor = .secondarySystemGroupedBackground
        button.normalBorderColor = UIColor.lightGray.withAlphaComponent(0.25)
        button.normalImageColor = .label
        button.addTarget(self, action: #selector(clickTimeline(_:)), for: .touchUpInside)
        return button
    }()

    /// 目标任务列表视图
    lazy var taskListView: GoalTaskListView = {
        let listView = GoalTaskListView(frame: .zero)
        listView.delegate = self
        listView.reorderDelegate = self
        return listView
    }()

    /// 目标任务控制器（执行任务更多菜单操作）
    private let taskController = GoalTaskController()

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTaskListView()
        setupAddView()
        setupTimelineButton()
        interactor.addObserver(self)

        /// 首次加载目标任务分组
        interactor.setNeedsRefresh()
        interactor.loadGroups()
    }

    deinit {
        interactor.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        taskListView.reloadDataIfNeeded()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        layoutTaskListView()
        layoutAddView()
        layoutTimelineButton()
    }

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    // MARK: - 目标任务列表视图

    private func setupTaskListView() {
        taskListView.expansionStates = GoalTaskGroupExpansionState(identifier: configuration.identifier)
        taskListView.placeholderProvider = interactor.placeholderProvider
        view.addSubview(taskListView)
        taskListView.addRefreshControl()
    }

    private func layoutTaskListView() {
        let layoutFrame = view.safeAreaFrame()
        let insetBottom = layoutFrame.maxY - (addView?.top ?? layoutFrame.maxY)
        taskListView.frame = view.bounds
        taskListView.contentInset = UIEdgeInsets(bottom: max(insetBottom, 0.0))
    }

    /// 目标任务分组数据发生改变
    private func taskGroupsDidChange(_ change: GoalPlanTaskChange? = nil) {
        taskListView.endRefreshing()
        taskListView.groups = interactor.groups
        taskListView.performUpdate(animated: true)

        guard let change = change else {
            return
        }

        switch change {
        case .create(let task):
            taskListView.revealGoalTask(task)
        case .update(let task, let change):
            taskListView.updateProgressChange(change, for: task)
        }
    }

    // MARK: - 添加视图

    private func setupAddView() {
        guard context.canAddTask() else {
            return
        }

        let addView = TPAddView()
        addView.normalBackgroundColor = configuration.addButtonBackColor()
        addView.didClickAdd = { [weak self] _ in
            self?.context.onAddTask()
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

    // MARK: - 时间线视图

    private func setupTimelineButton() {
        view.addSubview(timelineButton)
    }

    private func layoutTimelineButton() {
        let layoutFrame = view.safeAreaFrame()
        timelineButton.size = Config.timelineViewSize
        timelineButton.left = layoutFrame.minX + Config.timelineViewMargins.left
        timelineButton.bottom = layoutFrame.maxY - Config.timelineViewMargins.bottom
    }

    // MARK: - GoalPlanInteractorObserver

    func goalPlanInteractor(_ interactor: GoalPlanInteractor, didChangeGroups change: GoalPlanTaskChange?) {
        taskGroupsDidChange(change)
    }

    // MARK: - Event Response

    /// 点击时间线
    @objc func clickTimeline(_ button: UIButton) {
        TPImpactFeedback.impactWithSoftStyle()
        GoalPresenter.showTimeline(for: configuration)
    }

    // MARK: - GoalTaskListViewDelegate

    func goalTaskListView(_ listView: GoalTaskListView, didSelectGoalTask goalTask: GoalTask) {
        TPImpactFeedback.impactWithSoftStyle()
        GoalPresenter.showActionViewController(for: goalTask)
    }

    func goalTaskListView(_ listView: GoalTaskListView, didClickMoreForTask goalTask: GoalTask, sourceView: UIView) {
        let menuController = GoalTaskMenuController(task: goalTask)
        menuController.didSelectMenuActionType = { [weak self] type in
            self?.taskController.performMenuAction(type, for: goalTask)
        }

        menuController.showMenu(from: sourceView)
    }

    func goalTaskListView(_ listView: GoalTaskListView, didClickCheckboxForTask goalTask: GoalTask) {
        taskController.clickCheckbox(for: goalTask)
    }

    func goalTaskListViewHandleRefresh(_ listView: GoalTaskListView) {
        interactor.setNeedsRefresh()
        interactor.loadGroups()
    }
}

// MARK: - 任务排序
extension GoalDetailTasksViewController: TPCollectionDragInsertReorderDelegate {

    func collectionDragReorder(_ reorder: TPCollectionDragReorder, willBeginAt indexPath: IndexPath) {

    }

    func collectionDragReorder(_ reorder: TPCollectionDragReorder, canMoveItemAt indexPath: IndexPath) -> Bool {
        return interactor.sort.type == .manually
    }

    func collectionDragInsertReorder(_ reorder: TPCollectionDragInsertReorder, canInsertItemTo targetIndexPath: IndexPath, from sourceIndexPath: IndexPath) -> Bool {
        guard sourceIndexPath.section == targetIndexPath.section else {
            return false
        }

        return true
    }

    func collectionDragInsertReorder(_ reorder: TPCollectionDragInsertReorder, inserItemTo targetIndexPath: IndexPath, from sourceIndexPath: IndexPath, depth: Int) -> IndexPath? {
        guard targetIndexPath.row != sourceIndexPath.row,
              let goalPlan = interactor.goalPlan,
              let sourceTask = taskListView.goalTask(at: sourceIndexPath),
              let targetTask = taskListView.goalTask(at: targetIndexPath) else {
            return nil
        }

        var insertPosition: TodoTaskInsertPosition = .after
        if sourceIndexPath.row > targetIndexPath.row {
            insertPosition = .before
        }

        taskListView.moveItem(at: sourceIndexPath, to: targetIndexPath)

        GoalRepository.reorderGoalTask(sourceTask,
                                       postion: insertPosition,
                                       targetTask: targetTask,
                                       in: goalPlan)
        return targetIndexPath
    }
}
