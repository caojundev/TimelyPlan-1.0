//
//  GoalSummaryActionViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/13.
//

import Foundation
import UIKit

/// 目标任务「概览」操作内容视图控制器
class GoalSummaryActionViewController: TPTableSectionsViewController,
                                       GoalTaskEditInteractorObserver {

    // MARK: - 布局常量

    private enum Config {
        /// 专注时长区块顶部间距
        static let focusDurationHeaderHeight: CGFloat = 10.0
    }

    // MARK: - 数据

    /// 目标任务操作交互器
    private let interactor: GoalTaskEditInteractor

    /// 当前概览快照，用于判断进度是否改变
    private var summarySnapshot: GoalSummarySnapshot?

    /// 专注时长（秒）
    private var focusDuration: Int64?

    /// 专注时长数据提供者
    private lazy var focusDurationProvider: GoalTaskFocusStatsDataProvider = {
        let provider = GoalTaskFocusStatsDataProvider(task: interactor.task)
        provider.onDurationChanged = { [weak self] duration in
            self?.updateFocusDuration(with: duration)
        }
        return provider
    }()

    // MARK: - 单元格

    /// 进度概览卡片条目
    private let summaryCardItem = GoalSummaryCardTableCellItem()

    /// 专注时长条目
    private lazy var focusDurationCellItem: TPImageInfoTextValueTableCellItem = {
        let cellItem = TPImageInfoTextValueTableCellItem()
        cellItem.imageName = "schedule_time_24"
        cellItem.title = resGetString("Focus Duration")
        cellItem.valueConfig = self.makeDurationValueConfig(nil)
        cellItem.updater = { [weak self] in
            self?.updateFocusDurationCellItem()
        }
        cellItem.didSelectHandler = { [weak self] in
            self?.clickFocusDuration()
        }
        return cellItem
    }()

    /// 进度概览区块控制器
    private lazy var summarySectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.cellItems = [summaryCardItem]
        return sectionController
    }()

    /// 专注时长区块控制器
    private lazy var focusDurationSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = Config.focusDurationHeaderHeight
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [focusDurationCellItem]
        return sectionController
    }()

    // MARK: - 生命周期

    init(interactor: GoalTaskEditInteractor) {
        self.interactor = interactor
        super.init(style: .insetGrouped)

        /// 观察目标任务变化，进度改变时刷新概览卡片
        interactor.addObserver(self)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        interactor.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        sectionControllers = [summarySectionController, focusDurationSectionController]
        reloadData()
        reloadSummaryCard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        /// 每次展示都按最新任务刷新（进度可能在别的页签里被记录）
        reloadSummaryCard()
        focusDurationProvider.fetchDuration()
    }

    // MARK: - 进度概览

    /// 按最新任务刷新进度概览卡片
    private func reloadSummaryCard() {
        apply(makeSnapshot(for: interactor.task))
    }

    /// 时间进度或完成进度改变时刷新概览卡片
    private func reloadSummaryCardIfProgressChanged(for goalTask: GoalTask) {
        let snapshot = makeSnapshot(for: goalTask)

        /// 两处进度都未变化时无需刷新
        if let current = summarySnapshot,
           abs(current.timeProgress - snapshot.timeProgress) <= 0.00001,
           abs(current.taskProgress - snapshot.taskProgress) <= 0.00001 {
            return
        }

        apply(snapshot)
    }

    /// 应用快照刷新进度概览卡片
    private func apply(_ snapshot: GoalSummarySnapshot) {
        summarySnapshot = snapshot
        summaryCardItem.snapshot = snapshot

        /// 视图尚未加载或尚未加入窗口时只记录快照，展示时再统一刷新
        /// - Note: 在视图层级之外刷新单元格会触发 UITableView 布局警告
        guard isViewLoaded, view.window != nil else {
            return
        }

        adapter.reloadCell(forItem: summaryCardItem, with: .none)
    }

    /// 生成目标任务对应的进度快照
    private func makeSnapshot(for goalTask: GoalTask) -> GoalSummarySnapshot {
        return GoalSummaryCalculator.snapshot(for: GoalSummaryTask(task: goalTask))
    }

    // MARK: - 专注时长

    /// 刷新专注时长
    private func updateFocusDuration(with duration: Int64) {
        focusDuration = duration
        focusDurationCellItem.valueConfig = makeDurationValueConfig(duration)
        /// 视图尚未加入窗口时只更新数据，展示时单元格会按最新配置构建
        guard isViewLoaded, view.window != nil else {
            return
        }

        adapter.reloadCell(forItem: focusDurationCellItem, with: .none)
    }

    /// 按当前时长刷新时长单元格配置
    private func updateFocusDurationCellItem() {
        guard let focusDuration = focusDuration else {
            return
        }

        focusDurationCellItem.valueConfig = makeDurationValueConfig(focusDuration)
    }

    /// 生成时长值文本配置
    private func makeDurationValueConfig(_ duration: Int64?) -> TPTextAccessoryConfig {
        let text = duration.map { Duration(Int($0)).attributedTitle(symbolColor: .secondaryLabel) }
        let config = TPTextAccessoryConfig.valueText(text)
        config.valueMargins = UIEdgeInsets(left: 5.0, right: 15.0)
        return config
    }

    // MARK: - GoalTaskEditInteractorObserver

    /// 任务改变：时间进度或完成进度改变时刷新概览卡片
    func goalTaskEditInteractor(_ interactor: GoalTaskEditInteractor,
                                didUpdateTask task: GoalTask,
                                with change: GoalTaskChange?) {
        reloadSummaryCardIfProgressChanged(for: task)
    }

    // MARK: - 事件响应

    /// 点击专注时长卡片，展示该任务的专注统计
    private func clickFocusDuration() {
        FocusPresenter.showStatistics(for: interactor.task)
    }

    // MARK: - 外观

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }
}

// MARK: - GoalTask 转换 GoalSummaryTask

private extension GoalSummaryTask {

    init(task: GoalTask) {
        let now = Date()
        self.init(initialValue: Int(task.initialValue),
                  startDate: task.startDate ?? now.startOfDay(),
                  endDate: task.endDate ?? now.dateByAddingMonths(1)?.endOfDay() ?? now,
                  currentValue: Int(task.currentValue),
                  targetValue: Int(task.targetValue))
    }
}
