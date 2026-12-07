//
//  WSCalendarEventHeaderView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/7.
//

import Foundation
import UIKit

/// 日历事项列表的日期头视图。
///
/// 展示某一天的日期文案，并持有该天的日期：「今天」用主文字色高亮，
/// 点击时把日期回调给外部，由列表视图转交交互器打开这一天的事项列表。
class WSCalendarEventHeaderView: UIView {

    /// 布局尺寸
    private enum Metrics {

        /// 日期字号
        static let titleFont = UIFont.boldSystemFont(ofSize: 12.0)

        /// 日期文案与两侧的间距
        static let titleInsets = UIEdgeInsets(left: 8.0, right: 8.0)
    }

    // MARK: - 内容
    /// 日期文案
    let titleLabel: TPLabel = {
        let label = TPLabel()
        label.font = Metrics.titleFont
        label.textColor = .secondaryLabel
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.8
        label.edgeInsets = Metrics.titleInsets
        return label
    }()

    /// 日期文案
    var title: String? {
        get {
            return titleLabel.text
        }

        set {
            titleLabel.text = newValue
        }
    }

    /// 日期头对应的日期，为空时不响应点击
    var date: Date? {
        didSet {
            updateTitleColor()
        }
    }

    // MARK: - 交互
    /// 点击日期头的回调，参数为当前日期
    var didSelectHandler: ((Date) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(titleLabel)
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(didTap)))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 布局
    override func layoutSubviews() {
        super.layoutSubviews()

        titleLabel.frame = bounds
    }

    // MARK: - 状态
    /// 今天的日期头用主文字色，其余日期用次要文字色
    private func updateTitleColor() {
        titleLabel.textColor = date?.isToday == true ? .primary : .secondaryLabel
    }

    // MARK: - 点击
    @objc private func didTap() {
        guard let date = date else {
            return
        }
        
        TPImpactFeedback.impactWithSoftStyle()
        didSelectHandler?(date)
    }
}
