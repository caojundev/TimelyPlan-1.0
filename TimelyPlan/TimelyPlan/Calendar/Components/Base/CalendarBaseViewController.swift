//
//  CalendarBaseViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/5/11.
//

import Foundation
import UIKit

class CalendarBaseViewController: TPViewController,
                                  CalendarTitleViewProvider,
                                    CalendarPageViewDelegate {

    /// 标题视图
    var titleView: UIView? {
        return dateButton
    }
    
    /// 日期按钮
    lazy var dateButton: CalendarDateButton = {
        let button = CalendarDateButton()
        button.addTarget(self, action: #selector(clickDate(_:)), for: .touchUpInside)
        return button
    }()
    
    
    // MARK: - AddView
    /// 添加视图按钮
    private let addViewSize = CGSize(width: 50.0, height: 50.0)
    
    /// 添加视图边界间距
    private let addViewMargins = UIEdgeInsets(top: 10.0, left: 0.0, bottom: 10.0, right: 20.0)
    
    /// 添加视图
    private var addView: TPAddView?

    /// 任务快速添加控制器
    private(set) lazy var quickAddManager: TodoTaskQuickAddManager = {
        let options = TodoQuickAddOptions(showMoreSetting: false, forbidContinuousAdd: true)
        let manager = TodoTaskQuickAddManager(containerViewController: self, options: options)
        return manager
    }()
    
    /// 事项添加控制器
    private(set) lazy var addController: CalendarEventAddController = {
        let controller = CalendarEventAddController()
        controller.quickAddManager = quickAddManager
        return controller
    }()
    
    let eventProcessor = CalendarEventProcessor()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupAddView()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        layoutAddView()
    }
    
    private func layoutAddView() {
        let layoutFrame = view.safeAreaFrame()
        if let addView = addView {
            addView.size = addViewSize
            addView.bottom = layoutFrame.maxY - addViewMargins.bottom
            addView.right = layoutFrame.maxX - addViewMargins.right
        }
    }
    
    override var themeBackgroundColor: UIColor? {
        return .systemBackground
    }
    
    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemBackground
    }

    // MARK: - AddView
    private func setupAddView() {
        if canAddTask() {
            let addView = TPAddView()
            addView.normalBackgroundColor = .primary
            addView.didClickAdd = { [weak self] _ in
                TPImpactFeedback.impactWithLightStyle()
                self?.clickAddTask()
            }
           
            self.addView = addView
            self.view.insertSubview(addView, at: 999)
        }
    }
    
    func canAddTask() -> Bool {
        return true
    }
    
    func quickAddTaskDate() -> Date {
        return .now
    }
    
    func calendarPageDateChanged(_ date: Date) {
        // 子类重写
    }
    
    // MARK: - Event Response
    @objc func clickDate(_ button: UIButton) {
        
    }
    
    /// 点击添加任务
    func clickAddTask() {
        guard let addView = addView else {
            return
        }

        let menuController = EventAddMenuController(addTypes: [.calendar, .todo])
        menuController.didSelectMenuActionType = { [weak self] addType in
            guard let self = self else { return }
            let date = self.quickAddTaskDate()
            self.addController.performAddMenuAction(with: addType, on: date)
        }
        
        let sourceRect = addView.bounds.insetBy(dx: -5.0, dy: -5.0)
        menuController.showMenu(from: addView,
                                sourceRect: sourceRect,
                                isCovered: true)
    }
    
    func showQuickAddTask(on date: Date) {
        addController.showQuickAddTask(on: date)
    }
    
    func showQuickAddTask(with dateRange: DateInterval) {
        addController.showQuickAddTask(with: dateRange)
    }
    
    /// 显示事项列表
    func showEventList(on date: Date) {
        let options = CalendarEventListOptions(date: date)
        /// 列表内点击添加按钮，关闭列表后执行添加
        CalendarPresenter.showEventList(with: options) { [weak self] addType in
            guard let self = self else { return }
            let date = self.quickAddTaskDate()
            self.addController.performAddMenuAction(with: addType, on: date)
        }
    }
    
    // MARK: - CalendarPageViewDelegate
    func calendarPageView(_ pageView: CalendarPageView, didTapEvent event: CalendarEvent) {
        eventProcessor.clickEvent(event)
    }
    
    func calendarPageView(_ pageView: CalendarPageView, didTapAllDayMoreOnDate date: Date) {
        showEventList(on: date)
    }
    
    func calendarPageView(_ pageView: CalendarPageView, createEventWithDateRange dateRange: DateInterval) {
        showQuickAddTask(with: dateRange)
    }
    
    func calendarPageView(_ pageView: CalendarPageView, updateEvent event: CalendarEvent, withDateRange dateRange: DateInterval, completion: @escaping ((Bool) -> Void)) {
        eventProcessor.updateEvent(event, with: dateRange, completion: completion)
    }
    
    func calendarPageView(_ pageView: CalendarPageView, didScrollTo date: Date) {
        calendarPageDateChanged(date)
    }
    
    func calendarPageViewWillEndDragging(_ pageView: CalendarPageView, withTargetDate date: Date) {
        calendarPageDateChanged(date)
    }
}
