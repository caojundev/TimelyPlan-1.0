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
    var editingReview: GoalEditingReview

    // MARK: - 总结

    /// 复盘总结区块控制器（显示及编辑 summary）
    lazy var summarySectionController: TPNoteTableSectionController = { [weak self] in
        let sectionController = TPNoteTableSectionController()
        sectionController.headerItem.title = resGetString("Review Summary")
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
        cellItem.imageName = "schedule_time_24"
        cellItem.title = resGetString("Total Duration")
        cellItem.valueConfig = self.makeDurationValueConfig(self.editingReview.focusDuration)
        cellItem.isDisabled = true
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
        sectionController.headerItem.title = resGetString("Review Diagnosis")
        sectionController.headerItem.height = Config.sectionTitleHeaderHeight
        sectionController.headerItem.padding = Config.sectionHeaderPadding
        sectionController.footerItem.height = 0.0
        sectionController.cellItems = [diagnosisCellItem]
        return sectionController
    }()
    
    // MARK: - Initialization

    init(review: GoalEditingReview? = nil) {
        if let review = review {
            self.editingReview = review
            self.editType = .modify
        } else {
            self.editingReview = GoalEditingReview()
        }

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
        sectionControllers = [summarySectionController,
                              focusDurationSectionController,
                              diagnosisSectionController]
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
