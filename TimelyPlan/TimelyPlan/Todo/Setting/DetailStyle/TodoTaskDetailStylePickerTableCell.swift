//
//  TodoTaskDetailStylePickerTableCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/30.
//

import Foundation
import UIKit

class TodoTaskDetailStylePickerTableCellItem: TPBaseTableCellItem {

    /// 当前选中样式
    var selectedStyle: TodoTaskDetailStyle = .defaultStyle

    /// 选中样式回调
    var didSelectStyle: ((TodoTaskDetailStyle) -> Void)?

    override init() {
        super.init()
        selectionStyle = .none
        registerClass = TodoTaskDetailStylePickerTableCell.self
        height = 360.0
    }

    override func getLayout() -> TPBaseTableCellLayout {
        let layout = super.getLayout()
        if let cellWidth = cellWidth {
            layout.height = TodoTaskDetailStylePickerView.contentHeight(forWidth: cellWidth)
        }

        return layout
    }
}

class TodoTaskDetailStylePickerTableCell: TPBaseTableCell {

    override var cellItem: TPBaseTableCellItem? {
        didSet {
            guard let cellItem = cellItem as? TodoTaskDetailStylePickerTableCellItem else {
                return
            }

            pickerView.selectedStyle = cellItem.selectedStyle
        }
    }

    /// 样式选择视图
    private(set) var pickerView: TodoTaskDetailStylePickerView!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        pickerView = TodoTaskDetailStylePickerView()
        pickerView.didSelectStyle = { [weak self] style in
            self?.didSelectStyle(style)
        }

        contentView.addSubview(pickerView)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        pickerView.frame = bounds
    }

    private func didSelectStyle(_ style: TodoTaskDetailStyle) {
        guard let cellItem = cellItem as? TodoTaskDetailStylePickerTableCellItem else {
            return
        }

        cellItem.selectedStyle = style
        cellItem.didSelectStyle?(style)
    }
}
