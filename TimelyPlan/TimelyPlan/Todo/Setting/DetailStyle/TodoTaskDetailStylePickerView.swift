//
//  TodoTaskDetailStylePickerView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/30.
//

import Foundation
import UIKit

/// 任务详情样式选择视图
class TodoTaskDetailStylePickerView: UIView {

    /// 选中样式回调
    var didSelectStyle: ((TodoTaskDetailStyle) -> Void)?

    /// 当前选中的样式
    var selectedStyle: TodoTaskDetailStyle = .defaultStyle {
        didSet {
            guard selectedStyle != oldValue else {
                return
            }

            updateSelection(animated: true)
        }
    }

    /// 默认内容边距
    static let defaultContentInsets = UIEdgeInsets(top: 16.0, left: 24.0, bottom: 16.0, right: 24.0)

    /// 内容边距
    var contentInsets = TodoTaskDetailStylePickerView.defaultContentInsets

    /// 选项之间的间距（与左右边距保持一致）
    private static let itemSpacing: CGFloat = 24.0

    /// 选项最大宽度
    private static let maximumItemWidth: CGFloat = 150.0

    /// 选项视图
    private var optionViews: [TodoTaskDetailStyleOptionView] = []

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    convenience init(selectedStyle: TodoTaskDetailStyle) {
        self.init(frame: .zero)
        self.selectedStyle = selectedStyle
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSubviews()
    }

    // MARK: - Subviews

    private func setupSubviews() {
        backgroundColor = .clear

        var views: [TodoTaskDetailStyleOptionView] = []
        for style in TodoTaskDetailStyle.allCases {
            let optionView = TodoTaskDetailStyleOptionView(style: style)
            optionView.didClickHandler = { [weak self] in
                self?.selectStyle(style)
            }
            addSubview(optionView)
            views.append(optionView)
        }

        optionViews = views
        updateSelection(animated: false)
    }

    // MARK: - Selection

    private func selectStyle(_ style: TodoTaskDetailStyle) {
        guard selectedStyle != style else {
            return
        }

        selectedStyle = style
        didSelectStyle?(style)
    }

    private func updateSelection(animated: Bool) {
        for optionView in optionViews {
            let isSelected = optionView.style == selectedStyle
            optionView.setChecked(isSelected, animated: animated)
        }
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()

        let itemWidth = Self.itemWidth(forWidth: bounds.width, contentInsets: contentInsets)
        let itemHeight = TodoTaskDetailStyleOptionView.contentHeight(forWidth: itemWidth)
        let itemsCount = CGFloat(optionViews.count)
        let totalItemWidth = itemWidth * itemsCount
        let spacing = max(0.0, (bounds.width - totalItemWidth) / max(1.0, itemsCount + 1.0))
        for (index, optionView) in optionViews.enumerated() {
            let x = spacing + CGFloat(index) * (itemWidth + spacing)
            optionView.frame = CGRect(x: x,
                                      y: contentInsets.top,
                                      width: itemWidth,
                                      height: itemHeight)
        }
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let width = size.width > 0.0 ? size.width : bounds.width
        return CGSize(width: width, height: Self.contentHeight(forWidth: width, contentInsets: contentInsets))
    }

    /// 计算指定宽度下的内容高度
    static func contentHeight(forWidth width: CGFloat,
                              contentInsets: UIEdgeInsets = defaultContentInsets) -> CGFloat {
        let itemWidth = self.itemWidth(forWidth: width, contentInsets: contentInsets)
        return contentInsets.verticalLength + TodoTaskDetailStyleOptionView.contentHeight(forWidth: itemWidth)
    }

    private static func itemWidth(forWidth width: CGFloat, contentInsets: UIEdgeInsets) -> CGFloat {
        let itemsCount = CGFloat(TodoTaskDetailStyle.allCases.count)
        guard itemsCount > 0.0 else {
            return 0.0
        }

        let totalSpacing = contentInsets.horizontalLength + itemSpacing * max(0.0, itemsCount - 1.0)
        let availableWidth = max(0.0, (width - totalSpacing) / itemsCount)
        return min(availableWidth, maximumItemWidth)
    }
}

/// 任务详情样式选项视图
class TodoTaskDetailStyleOptionView: TPBaseButton {

    /// 选项对应的样式
    let style: TodoTaskDetailStyle

    /// 预览图区域宽高比
    private static let previewAspectRatio: CGFloat = 800.0 / 402.0

    /// 预览图与标题行间距
    private static let labelTopSpacing: CGFloat = 14.0

    /// 标题行高度
    private static let labelRowHeight: CGFloat = 24.0

    /// 勾选框尺寸
    private let checkboxSize = CGSize(width: 16.0, height: 16.0)

    /// 勾选框与标题间距
    private let checkboxTitleSpacing: CGFloat = 8.0

    /// 预览图
    private lazy var previewImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        return imageView
    }()

    /// 勾选框
    private lazy var checkbox: TPCircularCheckbox = {
        let checkbox = TPCircularCheckbox()
        checkbox.isUserInteractionEnabled = false
        checkbox.outerLineWidth = 1.8
        return checkbox
    }()

    /// 标题
    private lazy var nameLabel: TPLabel = {
        let label = TPLabel()
        label.font = .boldSystemFont(ofSize: 14.0)
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.isUserInteractionEnabled = false
        return label
    }()

    // MARK: - Init

    init(style: TodoTaskDetailStyle) {
        self.style = style
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Subviews

    override func setupContentSubviews() {
        super.setupContentSubviews()

        preferredTappedScale = 0.97
        normalBackgroundColor = .clear
        selectedBackgroundColor = .clear

        previewImageView.image = resGetImage(style.iconName)
        contentView.addSubview(previewImageView)
        contentView.addSubview(checkbox)
        contentView.addSubview(nameLabel)

        nameLabel.text = style.displayName
        accessibilityLabel = style.displayName

        updateSelectionStyle()
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()

        let previewHeight = Self.previewHeight(forWidth: bounds.width)
        previewImageView.frame = CGRect(x: 0.0,
                                        y: 0.0,
                                        width: bounds.width,
                                        height: previewHeight)

        let rowY = previewHeight + Self.labelTopSpacing
        let titleSize = nameLabel.sizeThatFits(CGSize(width: bounds.width,
                                                       height: Self.labelRowHeight))
        let rowWidth = min(bounds.width,
                           checkboxSize.width + checkboxTitleSpacing + titleSize.width)
        let rowStartX = (bounds.width - rowWidth) / 2.0

        checkbox.frame = CGRect(x: rowStartX,
                                y: rowY + (Self.labelRowHeight - checkboxSize.height) / 2.0,
                                width: checkboxSize.width,
                                height: checkboxSize.height)
        nameLabel.frame = CGRect(x: rowStartX + checkboxSize.width + checkboxTitleSpacing,
                                  y: rowY,
                                  width: max(0.0, rowWidth - checkboxSize.width - checkboxTitleSpacing),
                                  height: Self.labelRowHeight)
    }

    /// 选项总高度
    static func contentHeight(forWidth width: CGFloat) -> CGFloat {
        return previewHeight(forWidth: width) + labelTopSpacing + labelRowHeight
    }

    /// 预览图高度
    private static func previewHeight(forWidth width: CGFloat) -> CGFloat {
        return width * previewAspectRatio
    }

    // MARK: - Selection

    override func setChecked(_ checked: Bool, animated: Bool = false) {
        super.setChecked(checked, animated: animated)
        checkbox.setChecked(checked, animated: animated)
        updateSelectionStyle()
    }

    private func updateSelectionStyle() {
        let isSelected = isChecked
        let titleColor = resGetColor(.title)
        let checkboxColor: UIColor = isSelected ? .primary : titleColor

        checkbox.alpha = isSelected ? 1.0 : 0.4
        checkbox.innerColor = checkboxColor
        checkbox.outerColor = checkboxColor
        nameLabel.textColor = titleColor
        nameLabel.alpha = isSelected ? 1.0 : 0.5
        accessibilityTraits = isSelected ? [.button, .selected] : [.button]
    }
}
