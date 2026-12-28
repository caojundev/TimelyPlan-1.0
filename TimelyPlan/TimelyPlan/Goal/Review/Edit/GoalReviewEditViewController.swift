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
        guard let date = editingReview.reviewDate ?? editingReview.creationDate else {
            return ""
        }
        
        let string = date.yearMonthDayTimeWeekdaySymbolString(style: .full,
                                                              omitYear: true,
                                                              showRelativeDate: true,
                                                              slashFormatted: false)
        
        return string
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
    private lazy var focusDurationCellItem: TPStepperTableCellItem = { [weak self] in
        let cellItem = TPStepperTableCellItem()
        cellItem.selectionStyle = .none
        cellItem.imageName = "schedule_time_24"
        cellItem.value = self?.editingReview.focusDuration ?? 0
        cellItem.minimumValue = 0
        cellItem.maximumValue = 24 * 60 * 60
        cellItem.stepValue = 5 * 60
        cellItem.updater = { [weak self] in
            self?.updateFocusDurationCellItem()
        }
        cellItem.valueChanged = { [weak self] value in
            guard let self = self else { return }
            self.editingReview.focusDuration = value
            self.updateFocusDurationCellItem()
            self.adapter.reloadCell(forItem: self.focusDurationCellItem, with: .none)
        }
        return cellItem
    }()

    /// 专注时长区块控制器
    private lazy var focusDurationSectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.title = resGetString("Focus Duration")
        sectionController.headerItem.height = Config.sectionTitleHeaderHeight
        sectionController.headerItem.padding = Config.sectionHeaderPadding
        sectionController.cellItems = [focusDurationCellItem]
        return sectionController
    }()

    // MARK: - 诊断

    /// 诊断条目
    private lazy var diagnosisCellItem: TPFullSizeSegmentedMenuTableCellItem = { [weak self] in
        let cellItem = TPFullSizeSegmentedMenuTableCellItem()
        cellItem.height = 55.0
        cellItem.segmentedImageConfig.size = .size(5)
        cellItem.cornerRadius = AppLayout.Cell.segmentedMenuCornerRadius
        cellItem.menuItems = GoalReview.Diagnosis.segmentedMenuItems(style: .iconAndTitle, updater: { diagnosis, menuItem in
            menuItem.activeBackgroundColor = diagnosis.color
        })
        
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
        cellItem.height = 55.0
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

    /// 使用编辑模型初始化复盘编辑页
    /// - Parameters:
    ///   - review: 编辑模型
    ///   - editType: 编辑类型（新建 / 编辑）
    init(review: GoalEditingReview, editType: EditType = .modify) {
        self.editingReview = review
        self.editType = editType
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
        focusDurationCellItem.title = Duration(editingReview.focusDuration).localizedTitle
    }
}
