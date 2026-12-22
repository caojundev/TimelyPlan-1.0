//
//  GoalReviewEditViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/18.
//

import Foundation
import UIKit

/// 复盘编辑视图控制器
class GoalReviewEditViewController: TPTableSectionsViewController {

    struct Config {
        /// 区块标题内间距
        static let sectionHeaderPadding = UIEdgeInsets(top: 15.0,
                                                       left: 0.0,
                                                       bottom: 0.0,
                                                       right: 16.0)
        /// 日期区块顶部间距
        static let dateHeaderHeight: CGFloat = 10.0
        /// 专注时长区块顶部间距
        static let focusDurationHeaderHeight: CGFloat = 10.0
        /// 区块标题高度
        static let sectionTitleHeaderHeight: CGFloat = 50.0
    }

    /// 结束编辑
    var didEndEditing: ((GoalEditingReview) -> Void)?

    /// 编辑类型
    var editType: EditType = .create

    /// 当前编辑的复盘
    private(set) var editingReview: GoalEditingReview

    // MARK: - 日期

    /// 日期条目
    private lazy var dateCellItem: TPImageInfoTextValueTableCellItem = { [weak self] in
        let cellItem = TPImageInfoTextValueTableCellItem()
        cellItem.selectionStyle = .none
        cellItem.imageName = "calendar_24"
        cellItem.title = self?.reviewDateTitle ?? ""
        cellItem.updater = { [weak self] in
            self?.dateCellItem.title = self?.reviewDateTitle ?? ""
        }
        return cellItem
    }()

    /// 日期区块控制器
    private lazy var dateSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = Config.dateHeaderHeight
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [dateCellItem]
        return sectionController
    }()

    /// 复盘日期标题
    private var reviewDateTitle: String {
        return (editingReview.reviewDate ?? editingReview.creationDate)?.monthDayWeekdaySymbolString ?? ""
    }

    // MARK: - 总结

    /// 复盘总结区块控制器（显示及编辑 summary）
    lazy var summarySectionController: TPNoteTableSectionController = { [weak self] in
        let sectionController = TPNoteTableSectionController()
        sectionController.headerItem.title = resGetString("Summary")
        sectionController.headerItem.padding = Config.sectionHeaderPadding
        sectionController.noteCellItem.font = .boldSystemFont(ofSize: 14.0)
        sectionController.noteCellItem.updater = {
            self?.summarySectionController.note = self?.editingReview.summary
        }

        sectionController.noteEditingChanged = { [weak self] summary in
            self?.editingReview.summary = summary
        }

        return sectionController
    }()

    // MARK: - 专注时长

    /// 专注时长条目
    private lazy var focusDurationCellItem: TPImageInfoTextValueTableCellItem = {
        let cellItem = TPImageInfoTextValueTableCellItem()
        cellItem.selectionStyle = .none
        cellItem.imageName = "schedule_time_24"
        cellItem.title = resGetString("Total Duration")
        cellItem.valueConfig = self.makeDurationValueConfig(self.editingReview.focusDuration)
        cellItem.updater = { [weak self] in
            self?.updateFocusDurationCellItem()
        }
        return cellItem
    }()

    /// 专注时长区块控制器
    private lazy var focusDurationSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = Config.focusDurationHeaderHeight
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [focusDurationCellItem]
        return sectionController
    }()

    // MARK: - 诊断

    /// 诊断条目
    private lazy var diagnosisCellItem: TPFullSizeSegmentedMenuTableCellItem = { [weak self] in
        let cellItem = TPFullSizeSegmentedMenuTableCellItem()
        cellItem.cornerRadius = AppLayout.Cell.segmentedMenuCornerRadius
        cellItem.menuItems = GoalReview.Diagnosis.segmentedMenuItems()
        cellItem.updater = { [weak self] in
            guard let self = self else { return }
            self.diagnosisCellItem.selectedMenuTag = self.editingReview.diagnosis.tag
        }

        cellItem.didSelectMenuItem = { [weak self] menuItem in
            guard let diagnosis = GoalReview.Diagnosis(rawValue: menuItem.tag) else {
                return
            }

            self?.editingReview.diagnosis = diagnosis
        }

        return cellItem
    }()

      /// 诊断区块控制器
    private lazy var diagnosisSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.title = resGetString("Diagnosis")
        sectionController.headerItem.height = Config.sectionTitleHeaderHeight
        sectionController.headerItem.padding = Config.sectionHeaderPadding
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [diagnosisCellItem]
        return sectionController
    }()

    // MARK: - 状态

    /// 状态条目
    private lazy var stateCellItem: GoalReviewStatePickerTableCellItem = { [weak self] in
        let cellItem = GoalReviewStatePickerTableCellItem()
        cellItem.value = self?.editingReview.state ?? 3
        cellItem.updater = { [weak self] in
            guard let self = self else { return }
            self.stateCellItem.value = self.editingReview.state
        }

        cellItem.valueDidChange = { [weak self] state in
            guard let self = self else { return }
            self.editingReview.state = state
            self.updateStateHeader()
            self.adapter.updateHeaderFooterView(forSectionObject: self.stateSectionController)
        }

        return cellItem
    }()

    /// 状态区块控制器
    private lazy var stateSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.title = resGetString("State")
        sectionController.headerItem.height = Config.sectionTitleHeaderHeight
        sectionController.headerItem.padding = Config.sectionHeaderPadding
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [stateCellItem]
        return sectionController
    }()

    // MARK: - 快照

    /// 快照区块控制器
    private lazy var snapshotSectionController: GoalReviewSnapshotSectionController = { [weak self] in
        let sectionController = GoalReviewSnapshotSectionController()
        sectionController.snapshots = self?.editingReview.snapshots ?? []
        return sectionController
    }()

    // MARK: - Initialization

    /// 编辑已有复盘
    init(review: GoalEditingReview) {
        self.editingReview = review
        self.editType = .modify
        super.init(style: .insetGrouped)
    }

    /// 在指定目标计划下新建复盘
    init(goalPlan: GoalPlanFeature) {
        var editingReview = GoalEditingReview()
        editingReview.creationDate = .now
        editingReview.reviewDate = .now
        editingReview.goalPlan = goalPlan
        editingReview.snapshots = [
            GoalReview.Snapshot(colorHex: "456FEF", title: "阅读 30 分钟", amount: 30),
            GoalReview.Snapshot(colorHex: "34D399", title: "跑步 5 公里", amount: 5),
            GoalReview.Snapshot(colorHex: "F87171", title: "熬夜", amount: -1),
            GoalReview.Snapshot(colorHex: "FBBF24", title: "背单词 50 个", amount: 50),
            GoalReview.Snapshot(colorHex: "8B5CF6", title: "喝水 2 升", amount: 2000)
        ]
        self.editingReview = editingReview
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.leftBarButtonItem = chevronDownCancelButtonItem
        navigationItem.rightBarButtonItem = doneBarButtonItem
        wrapperView.isKeyboardAdjusterEnabled = true
        tableView.keyboardDismissMode = .onDrag
        updateTitle()
        adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        sectionControllers = [dateSectionController,
                              snapshotSectionController,
                              focusDurationSectionController,
                              diagnosisSectionController,
                              stateSectionController,
                              summarySectionController]
        updateStateHeader()
        reloadData()
    }

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    // MARK: - Title

    func updateTitle() {
        if editType == .create {
            title = resGetString("New Goal Review")
        } else {
            title = resGetString("Edit Goal Review")
        }
    }

    override func clickDone() {
        UIResponder.resignCurrentFirstResponder()
        didEndEditing?(editingReview)
        dismiss(animated: true, completion: nil)
    }

    // MARK: - 状态刷新

    /// 更新状态区块标题文本
    private func updateStateHeader() {
        stateSectionController.headerItem.valueConfig = .valueText(stateText(for: editingReview.state))
    }

    /// 状态对应的文本信息
    private func stateText(for state: Int) -> String {
        let level = min(max(state, 1), GoalReviewStateLevel.names.count)
        return resGetString(GoalReviewStateLevel.names[level - 1])
    }

    // MARK: - 专注时长刷新

    /// 刷新专注时长单元格
    private func updateFocusDurationCellItem() {
        focusDurationCellItem.valueConfig = makeDurationValueConfig(editingReview.focusDuration)
    }

    /// 生成时长值文本配置
    private func makeDurationValueConfig(_ duration: Duration?) -> TPTextAccessoryConfig {
        let text = duration.map { Duration($0).attributedTitle(symbolColor: .secondaryLabel) }
        let config = TPTextAccessoryConfig.valueText(text)
        config.valueMargins = UIEdgeInsets(left: 5.0, right: 15.0)
        return config
    }
}
