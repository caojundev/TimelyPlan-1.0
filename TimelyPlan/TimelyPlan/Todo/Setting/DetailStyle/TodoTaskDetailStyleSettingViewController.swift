//
//  TodoTaskDetailStyleSettingViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/30.
//

import Foundation
import UIKit

class TodoTaskDetailStyleSettingViewController: TPTableSectionsViewController {

    /// 保存后回调
    var didSaveStyle: ((TodoTaskDetailStyle) -> Void)?

    /// 当前选中的样式
    private var selectedStyle: TodoTaskDetailStyle

    /// 样式选择单元格条目
    private lazy var pickerCellItem: TodoTaskDetailStylePickerTableCellItem = {
        let cellItem = TodoTaskDetailStylePickerTableCellItem()
        cellItem.selectedStyle = selectedStyle
        cellItem.updater = { [weak self] in
            guard let self = self else {
                return
            }

            self.pickerCellItem.selectedStyle = self.selectedStyle
        }

        cellItem.didSelectStyle = { [weak self] style in
            self?.selectedStyle = style
        }

        return cellItem
    }()

    /// 样式选择区块
    private lazy var sectionController: TPTableItemSectionController = {
        let sectionController = TPTableItemSectionController()
        sectionController.headerItem.height = 10.0
        sectionController.cellItems = [pickerCellItem]
        return sectionController
    }()

    // MARK: - Init

    init(selectedStyle: TodoTaskDetailStyle = TodoSetting.shared.detailStyle) {
        self.selectedStyle = selectedStyle
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("Task Detail Style")
        self.setupActionsBar(actions: [saveAction])
        self.adapter.cellStyle.backgroundColor = .secondarySystemGroupedBackground
        self.adapter.cellStyle.selectedBackgroundColor = .secondarySystemGroupedBackground
        self.sectionControllers = [sectionController]
        self.reloadData()
    }

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    // MARK: - Save

    override func clickSave() {
        if TodoSetting.shared.detailStyle != selectedStyle {
            TodoSetting.shared.detailStyle = selectedStyle
        }

        let style = selectedStyle
        let didSaveStyle = self.didSaveStyle
        self.navigationController?.popViewController(animated: true)
        callback(after: 0.2) {
            didSaveStyle?(style)
        }
    }
}
