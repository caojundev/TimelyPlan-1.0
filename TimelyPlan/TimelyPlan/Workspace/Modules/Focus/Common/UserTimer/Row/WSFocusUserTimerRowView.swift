//
//  WSFocusUserTimerRowView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/25.
//

import Foundation
import UIKit

// MARK: - 行视图

/// 用户计时器行视图。
///
/// 承载一个 `WSFocusUserTimerInfoView`，提供卡片底色、圆角与内边距。
/// 整行与行内开始按钮响应同一点击，卡片本身不做按下高亮；尺寸由外部决定。
class WSFocusUserTimerRowView: WSRowView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 卡片底色
        static let backColor = Color(light: 0x000000, 0.05, dark: 0xFFFFFF, 0.10)
        
        /// 卡片圆角
        static let cornerRadius: CGFloat = 12.0
        
        /// 卡片内边距
        static let contentInsets = UIEdgeInsets(left: 8.0, right: 6.0)
    }
    
    /// 当前展示的计时器
    private(set) var dataItem: WSFocusUserTimerDataItem?
    
    /// 计时器信息视图
    private let infoView = WSFocusUserTimerInfoView()
    
    /// 点击开始按钮回调
    var didClickStartHandler: ((WSFocusUserTimerDataItem) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        normalBackColor = Metrics.backColor
        contentCornerRadius = Metrics.cornerRadius
        infoView.padding = Metrics.contentInsets
        
        /// 整行与开始按钮响应同一点击，卡片本身不做高亮
        isHighlightEnabled = false
        infoView.didClickStartHandler = { [weak self] dataItem in
            self?.didClickStartHandler?(dataItem)
        }
        addSubview(infoView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 布局
    override func layoutSubviews() {
        super.layoutSubviews()
        
        infoView.frame = layoutFrame()
    }
    
    // MARK: - 渲染
    /// 更新展示的计时器。传 nil 时清空内容
    func update(with dataItem: WSFocusUserTimerDataItem?) {
        self.dataItem = dataItem
        infoView.update(with: dataItem)
        setNeedsLayout()
    }
    
    // MARK: - 交互
    /// 点击行：与点击行内开始按钮效果一致
    override func didSelectRow() {
        guard let dataItem = dataItem else {
            return
        }
        
        didClickStartHandler?(dataItem)
    }
}
