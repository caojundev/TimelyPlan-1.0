//
//  GoalDetailOverviewViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/15.
//

import Foundation
import UIKit

/// 目标详情「概览」内容视图控制器
///
/// 使用 `TPTableSectionsViewController` 列表展示目标计划的概览卡片。
class GoalDetailOverviewViewController: TPTableSectionsViewController,
                                         GoalPlanInteractorObserver {

    // MARK: - 布局常量

    private enum Config {
        /// 专注时长区块顶部间距
        static let focusDurationHeaderHeight: CGFloat = 10.0
        /// 备注区块标题内间距
        static let noteHeaderPadding = UIEdgeInsets(top: 15.0, left: 0.0, bottom: 0.0, right: 16.0)
    }

    // MARK: - 数据

    /// 目标详情构建上下文
    private let context: GoalDetailContentContext

    /// 目标计划交互器
    private var interactor: GoalPlanInteractor {
        return context.interactor
    }

    /// 是否正在编辑备注
    private var isEditingNote = false

    /// 目标总专注时长（秒）
    private var focusDuration: Int64?

    // MARK: - 单元格

    /// 目标概览卡片条目
    private let summaryCardItem = GoalOverviewCardTableCellItem()

    /// 目标总专注时长条目
    private lazy var focusDurationCellItem: TPImageInfoTextValueTableCellItem = {
        let cellItem = TPImageInfoTextValueTableCellItem()
        cellItem.imageName = "schedule_time_24"
        cellItem.title = resGetString("Total Duration")
        cellItem.valueConfig = self.makeDurationValueConfig(nil)
        cellItem.isDisabled = true
        cellItem.updater = { [weak self] in
            self?.updateFocusDurationCellItem()
        }
        cellItem.didSelectHandler = { [weak self] in
            self?.clickFocusDuration()
        }
        return cellItem
    }()

    /// 目标总专注时长数据提供者
    private lazy var focusDurationProvider: GoalPlanFocusStatsDataProvider? = { [weak self] in
        guard let self = self, let goalPlan = self.interactor.goalPlan else {
            return nil
        }

        let provider = GoalPlanFocusStatsDataProvider(goalPlan: goalPlan)
        provider.onDurationChanged = { [weak self] duration in
            self?.updateFocusDuration(with: duration)
        }
        return provider
    }()

    /// 目标概览区块控制器
    private lazy var summarySectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.cellItems = [summaryCardItem]
        return sectionController
    }()

    /// 目标总专注时长区块控制器
    private lazy var focusDurationSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = Config.focusDurationHeaderHeight
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [focusDurationCellItem]
        return sectionController
    }()

    /// 目标备注区块控制器
    private lazy var noteSectionController: TPNoteTableSectionController = { [weak self] in
        let sectionController = TPNoteTableSectionController()
        sectionController.headerItem.padding = Config.noteHeaderPadding
        sectionController.noteCellItem.font = .boldSystemFont(ofSize: 14.0)
        sectionController.noteCellItem.updater = { [weak self] in
            guard let self = self, !self.isEditingNote else {
                return
            }
            sectionController.note = self.interactor.goalPlan?.note
        }

        sectionController.noteEditingChanged = { [weak self] _ in
            self?.isEditingNote = true
        }

        sectionController.noteDidEndEditing = { [weak self] note in
            guard let self = self else { return }
            self.isEditingNote = false
            self.updateNote(note)
        }

        return sectionController
    }()

    // MARK: - 初始化

    init(context: GoalDetailContentContext) {
        self.context = context
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        interactor.removeObserver(self)
    }

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        wrapperView.isKeyboardAdjusterEnabled = true
        tableView.keyboardDismissMode = .onDrag
        adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        interactor.addObserver(self)
        reloadSummaryCard()
        reloadFocusDuration()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadSummaryCard()
        reloadFocusDuration()
    }

    // MARK: - 数据刷新

    /// 按最新目标计划刷新概览卡片与备注
    private func reloadSummaryCard() {
        if let goalPlan = interactor.goalPlan {
            summaryCardItem.snapshot = GoalPlanOverviewSnapshot(plan: goalPlan)
            if !isEditingNote, noteSectionController.note != goalPlan.note {
                noteSectionController.note = goalPlan.note
            }
            sectionControllers = [summarySectionController,
                                  focusDurationSectionController,
                                  noteSectionController]
        } else {
            summaryCardItem.snapshot = nil
            sectionControllers = []
        }
        reloadData()
    }

    /// 刷新目标总专注时长
    private func reloadFocusDuration() {
        if let goalPlan = interactor.goalPlan {
            focusDurationProvider?.goalPlan = goalPlan
        }
        focusDurationProvider?.fetchDuration()
    }

    /// 更新目标总专注时长
    private func updateFocusDuration(with duration: Int64) {
        focusDuration = duration
        focusDurationCellItem.valueConfig = makeDurationValueConfig(duration)
        focusDurationCellItem.isDisabled = false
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

    /// 保存目标备注
    private func updateNote(_ note: String?) {
        guard let goalPlan = interactor.goalPlan, goalPlan.note != note else {
            return
        }

        var editingPlan = goalPlan.editingPlan
        editingPlan.note = note
        GoalRepository.updateGoalPlan(goalPlan, with: editingPlan)
    }

    /// 点击专注时长卡片，展示该目标计划的专注统计
    private func clickFocusDuration() {
        guard let provider = focusDurationProvider,
              let goalPlan = interactor.goalPlan else {
            return
        }

        let vc = GoalPlanFocusStatsViewController(goalPlan: goalPlan, tasks: provider.tasks)
        vc.showAsNavigationRoot()
    }

    // MARK: - GoalPlanInteractorObserver

    func goalPlanInteractorDidChangeGoalInfo(_ interactor: GoalPlanInteractor) {
        reloadSummaryCard()
    }

    // MARK: - 外观

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    /// 嵌入容器的内容控制器只更新自身背景，不覆盖顶层导航栏外观
    override func themeDidChange() {
        updateBackgroundTheme()
    }
}
