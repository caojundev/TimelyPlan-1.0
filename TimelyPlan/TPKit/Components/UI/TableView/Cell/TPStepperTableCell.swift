//
//  TPStepperTableCell.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/28.
//

import Foundation
import UIKit

class TPStepperTableCellItem: TPImageInfoTableCellItem {

    /// 当前数值
    var value: Int = 0

    /// 最小值
    var minimumValue: Int = 0

    /// 最大值
    var maximumValue: Int = 24 * 60 * 60

    /// 步长，默认 5 分钟（单位：秒）
    var stepValue: Int = 5 * 60

    /// 数值改变回调
    var valueChanged: ((Int) -> Void)?

    /// 步进器尺寸
    var stepperSize: CGSize {
        return CGSize(width: 80.0, height: 40.0)
    }

    override init() {
        super.init()
        self.selectionStyle = .none
        self.registerClass = TPStepperTableCell.self
    }

    override func getLayout() -> TPBaseTableCellLayout {
        let layout = super.getLayout()
        layout.rightViewSize = stepperSize
        return layout
    }
}

protocol TPStepperTableCellDelegate: AnyObject {

    /// 步进器值改变
    func stepperTableCellValueChanged(_ cell: TPStepperTableCell)
}

class TPStepperTableCell: TPImageInfoTableCell {

    override var cellItem: TPBaseTableCellItem? {
        didSet {
            guard let cellItem = cellItem as? TPStepperTableCellItem else {
                return
            }

            stepper.minimumValue = cellItem.minimumValue
            stepper.maximumValue = cellItem.maximumValue
            stepper.step = cellItem.stepValue
            stepper.value = cellItem.value
            rightViewSize = cellItem.stepperSize
            setNeedsLayout()
        }
    }

    private(set) lazy var stepper: TPStepperView = {
        let stepper = TPStepperView()
        stepper.showsValue = false
        stepper.buttonSize = .size(7 )
        stepper.valueDidChange = { [weak self] value in
            guard let self = self else {
                return
            }

            if let delegate = self.delegate as? TPStepperTableCellDelegate {
                delegate.stepperTableCellValueChanged(self)
            }

            if let cellItem = self.cellItem as? TPStepperTableCellItem {
                cellItem.value = value
                cellItem.valueChanged?(value)
            }
        }
        return stepper
    }()

    override func setupContentSubviews() {
        super.setupContentSubviews()
        rightView = stepper
        rightViewSize = stepperSize
    }

    /// 步进器默认尺寸
    private var stepperSize: CGSize {
        return CGSize(width: 80.0, height: 40.0)
    }
}
