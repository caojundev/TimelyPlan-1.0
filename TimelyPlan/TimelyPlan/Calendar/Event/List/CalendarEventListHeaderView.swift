//
//  CalendarEventListHeaderView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/5/31.
//

import Foundation
import UIKit

class CalendarEventListHeaderView: UIView {

    var didSelectAddType: ((EventAddType) -> Void)?
    
    var date: Date? {
        didSet {
            updateDateInfo()
        }
    }
    
    // MARK: - AddButton
    /// 添加按钮尺寸
    private let addButtonSize = CGSize(width: 40.0, height: 40.0)
    
    /// 添加按钮
    private lazy var addButton: TPImageButton = {
        let button = TPImageButton()
        button.normalImage = resGetImage("plus_24")
        button.normalImageColor = .label
        button.addTarget(self, action: #selector(clickAdd(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 日期标签
    private lazy var dateInfoView: TPInfoView = {
        let view = TPInfoView()
        view.padding = UIEdgeInsets(vertical: 2.0)
        view.titleConfig.font = .boldSystemFont(ofSize: 16.0)
        view.titleConfig.textColor = resGetColor(.title)
        view.titleConfig.textAlignment = .left
        
        view.subtitleConfig.font = .boldSystemFont(ofSize: 10.0)
        view.subtitleConfig.textColor = .secondaryLabel
        view.subtitleConfig.textAlignment = .left
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .systemBackground
        self.padding = UIEdgeInsets(horizontal: 16.0)
        addSubview(dateInfoView)
        addSubview(addButton)
        addSeparator(position: .bottom)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let layoutFrame = self.layoutFrame()
        dateInfoView.width = layoutFrame.width / 2.0
        dateInfoView.height = layoutFrame.height
        dateInfoView.left = layoutFrame.minX
        dateInfoView.top = layoutFrame.minY
        
        /// 添加按钮位于右侧，垂直居中
        addButton.size = addButtonSize
        addButton.right = layoutFrame.maxX
        addButton.centerY = layoutFrame.midY
    }
    
    func updateDateInfo() {
        dateInfoView.title = date?.yearMonthDayString(omitYear: true, showRelativeDate: false)
        dateInfoView.subtitle = date?.weekdaySymbol(style: .full)
    }
    
    // MARK: - Event Response
    @objc private func clickAdd(_ button: UIButton) {
        let eventAddTypes: [EventAddType] = [.calendar, .todo]
        let popoverView = TPMenuListPopoverView()
        let menuItem = TPMenuItem.item(with: eventAddTypes) { _, action in
            action.handleBeforeDismiss = true
        }
        
        popoverView.menuItems = [menuItem]
        popoverView.didSelectMenuAction = { action in
            guard let type = EventAddType(rawValue: action.tag) else {
                return
            }
            
            self.didSelectAddType?(type)
        }
        
        popoverView.show(from: self,
                         sourceRect: self.bounds,
                         isCovered: false,
                         preferredPosition: .bottomLeft,
                         permittedPositions: [.bottomLeft, .topLeft],
                         animated: true)
    }
}
