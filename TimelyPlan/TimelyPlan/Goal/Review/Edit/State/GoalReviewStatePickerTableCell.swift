//
//  GoalReviewStatePickerTableCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/21.
//

import Foundation
import UIKit

// MARK: - 单元格条目

/// 复盘状态选择单元格条目
final class GoalReviewStatePickerTableCellItem: TPBaseTableCellItem {

    /// 状态值（1...5）
    var value: Int = 3

    /// 状态改变回调
    var valueDidChange: ((Int) -> Void)?

    override init() {
        super.init()
        registerClass = GoalReviewStatePickerTableCell.self
        selectionStyle = .none
        height = 70.0
    }
}

// MARK: - 单元格

/// 复盘状态选择单元格
final class GoalReviewStatePickerTableCell: TPBaseTableCell {

    /// 状态选择视图
    private let pickerView = GoalReviewStatePickerView()

    override var cellItem: TPBaseTableCellItem? {
        didSet {
            guard let cellItem = cellItem as? GoalReviewStatePickerTableCellItem else {
                return
            }

            pickerView.setValue(cellItem.value, animated: false)
        }
    }

    override func setupContentSubviews() {
        super.setupContentSubviews()
        contentView.addSubview(pickerView)
        pickerView.onChange = { [weak self] value in
            guard let self = self,
                  let cellItem = self.cellItem as? GoalReviewStatePickerTableCellItem else {
                return
            }

            cellItem.value = value
            cellItem.valueDidChange?(value)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        pickerView.frame = availableLayoutFrame()
        let backgroundColor = style?.backgroundColor ?? .secondarySystemGroupedBackground
        if pickerView.gapColor != backgroundColor {
            pickerView.gapColor = backgroundColor
        }
    }
}
