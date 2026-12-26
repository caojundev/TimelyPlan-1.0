//
//  GoalDetailViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/8/30.
//

import Foundation
import UIKit

/// 目标计划详情容器视图控制器
///
/// 负责导航栏、顶部类型切换菜单、进度条等公共内容，
/// 具体的详情内容由 `GoalDetailContentType` 对应的子视图控制器承载。
class GoalDetailViewController: TPMultiColumnDetailViewController,
                                GoalPlanInteractorObserver {

    struct Config {
        /// 顶部菜单水平边距
        static let horizontalMargin: CGFloat = 16.0
        /// 顶部菜单上边距
        static let segmentedMenuTopMargin: CGFloat = 12.0
        /// 顶部菜单高度
        static let segmentedMenuHeight: CGFloat = 42.0
        /// 进度条高度
        static let progressHeight: CGFloat = 8.0
        /// 内容视图上边距
        static let contentTopMargin: CGFloat = 8.0
    }

    /// 进度条高度
    var progressHeight: CGFloat {
        return Config.progressHeight
    }

    /// 顶部类型切换菜单
    private lazy var segmentedMenuView: TPSegmentedMenuView = {
        let view = TPSegmentedMenuView()
        view.normalBackgroundColor = .secondarySystemGroupedBackground
        view.padding = UIEdgeInsets(value: 3.0)
        view.cornerRadius = 12.0
        view.didSelectMenuItem = { [weak self] menuItem in
            guard let self = self,
                  let contentType = GoalDetailContentType(rawValue: menuItem.tag) else {
                return
            }

            self.selectContentType(contentType)
        }
        return view
    }()

    /// 进度条
    private(set) lazy var progressView: TPBarProgressView = {
        let view = TPBarProgressView(frame: .zero, style: .horizontal)
        view.isUserInteractionEnabled = false
        view.cornerRadius = 0.0
        return view
    }()

    /// 标题视图
    private lazy var titleView: TPImageTitleView = {
        let view = TPImageTitleView()
        view.padding = .zero
        view.titleConfig.font = BOLD_BODY_FONT
        view.titleConfig.textAlignment = .center
        return view
    }()

    /// 更多按钮
    private lazy var moreBarButtonItem: UIBarButtonItem = {
        return UIBarButtonItem(customView: moreButton)
    }()

    private lazy var moreButton: TPDefaultButton = {
        let button = TPDefaultButton()
        button.padding = UIEdgeInsets(horizontal: 5.0)
        button.image = resGetImage("ellipsis_24")
        button.imageConfig.color = resGetColor(.title)
        button.addTarget(self, action: #selector(clickMore(_:)), for: .touchUpInside)
        return button
    }()

    /// 目标计划交互器（顶层与内容视图控制器共享）
    let interactor: GoalPlanInteractor

    /// 已创建的内容视图控制器缓存
    private var contentViewControllers: [GoalDetailContentType: UIViewController] = [:]

    /// 当前选中的内容类型
    private(set) var currentContentType: GoalDetailContentType = .task

    // MARK: - Initialization

    init(configuration: GoalListConfiguration) {
        self.interactor = GoalPlanInteractor(configuration: configuration)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configuration

    /// 是否显示顶部进度条
    var showsProgressView: Bool {
        return true
    }

    /// 允许展示的详情内容类型（子类可重写，例如收件箱仅展示任务列表）
    var detailContentTypes: [GoalDetailContentType] {
        return GoalDetailContentType.allCases
    }

    /// 默认选中的内容类型（子类可重写）
    var defaultContentType: GoalDetailContentType {
        return .task
    }

    /// 是否显示顶部类型切换菜单
    private var showsSegmentedMenuView: Bool {
        return detailContentTypes.count > 1
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.titleView = titleView
        navigationItem.rightBarButtonItem = moreBarButtonItem
        interactor.addObserver(self)
        updateInitialContent()
        setupSegmentedMenuView()
        setupProgressView()
        updateGoalInfo()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        layoutHeaderViews()
    }

    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }

    /// 内容视图 frame：位于顶部菜单与进度条下方
    override func contentViewFrame() -> CGRect {
        let top = contentTop()
        let height = max(view.height - top, 0.0)
        return CGRect(x: 0.0, y: top, width: view.width, height: height)
    }

    // MARK: - Setup

    private func setupSegmentedMenuView() {
        guard showsSegmentedMenuView else {
            return
        }
        
        /// 首次构建菜单项，后续数目变化仅更新对应菜单项
        let menuItems = detailContentTypes.map { type -> TPSegmentedMenuItem in
            let menuItem = TPSegmentedMenuItem()
            menuItem.identifier = type.identifier
            menuItem.tag = type.tag
            menuItem.title = segmentedTitle(for: type)
            return menuItem
        }
        
        segmentedMenuView.menuItems = menuItems
        segmentedMenuView.selectMenu(withTag: currentContentType.tag, animated: false)
        view.addSubview(segmentedMenuView)
    }
    
    /// 更新指定内容类型的菜单项标题（仅刷新该菜单项）
    private func updateSegmentedMenuItem(for type: GoalDetailContentType) {
        guard showsSegmentedMenuView,
              detailContentTypes.contains(type) else {
            return
        }
        
        segmentedMenuView.updateMenuItem(withIdentifier: type.identifier,
                                         title: segmentedTitle(for: type))
    }
    
    private func segmentedTitle(for type: GoalDetailContentType) -> TextRepresentable {
        let titleString = type.title.attributedString
        let countText: String
        switch type {
        case .overview:
            return titleString
        case .task:
            let completedCount = interactor.numberOfCompletedGoalTasks()
            let totalCount = interactor.numberOfGoalTasks()
            countText = "\(completedCount)/\(totalCount)"
        case .review:
            countText = "\(interactor.numberOfGoalReviews())"
        }
        
        let countFont = UIFont.systemFont(ofSize: 10.0, weight: .medium)
        let countString: ASAttributedString = "\("(\(countText))", .font(countFont))"
        return titleString + countString
    }

    private func setupProgressView() {
        guard showsProgressView else {
            return
        }

        view.addSubview(progressView)
    }

    private func layoutHeaderViews() {
        let safeFrame = view.safeAreaFrame()
        var top = safeFrame.minY

        if showsProgressView {
            progressView.frame = CGRect(x: 0.0,
                                        y: top,
                                        width: view.width,
                                        height: Config.progressHeight)
            top = progressView.frame.maxY
        }

        if showsSegmentedMenuView {
            top += Config.segmentedMenuTopMargin
            let left = safeFrame.minX + Config.horizontalMargin
            let width = max(safeFrame.width - Config.horizontalMargin * 2.0, 0.0)
            segmentedMenuView.frame = CGRect(x: left,
                                             y: top,
                                             width: width,
                                             height: Config.segmentedMenuHeight)
        }
    }

    /// 内容视图顶部位置
    private func contentTop() -> CGFloat {
        let safeFrame = view.safeAreaFrame()
        var top = safeFrame.minY
        var hasHeader = false

        if showsProgressView {
            top += Config.progressHeight
            hasHeader = true
        }

        if showsSegmentedMenuView {
            top += Config.segmentedMenuTopMargin + Config.segmentedMenuHeight
            hasHeader = true
        }

        if hasHeader {
            top += Config.contentTopMargin
        }

        return top
    }

    // MARK: - Content

    private func updateInitialContent() {
        currentContentType = defaultContentType
        if !detailContentTypes.contains(currentContentType),
           let firstType = detailContentTypes.first {
            currentContentType = firstType
        }
        
        updateContentViewController(with: .none)
    }

    private func selectContentType(_ contentType: GoalDetailContentType) {
        guard detailContentTypes.contains(contentType),
              contentType != currentContentType else {
            return
        }

        let style = SlideStyle.horizontalStyle(fromValue: currentContentType.rawValue,
                                               toValue: contentType.rawValue)
        currentContentType = contentType
        updateContentViewController(with: style)
    }

    private func updateContentViewController(with style: SlideStyle) {
        let viewController = makeContentViewController(for: currentContentType)
        setContentViewController(viewController, withAnimationStyle: style)
        /// 选项卡切换后立即应用顶层导航栏配色
        updateNavigationBarTheme()
    }

    /// 获取内容视图控制器（懒创建并缓存）
    private func makeContentViewController(for contentType: GoalDetailContentType) -> UIViewController {
        if let viewController = contentViewControllers[contentType] {
            return viewController
        }

        let context = GoalDetailContentContext(
            configuration: interactor.configuration,
            interactor: interactor,
            canAddTask: { [weak self] in
                return self?.canAddGoal() ?? false
            },
            onAddTask: { [weak self] in
                self?.handleAddTask()
            }
        )
        let viewController = contentType.makeViewController(with: context)
        contentViewControllers[contentType] = viewController
        return viewController
    }

    // MARK: - Update

    private func updateGoalInfo(animated: Bool = false) {
        updateTitle()
        updateProgressView(animated: animated)
    }

    /// 更新标题
    private func updateTitle() {
        titleView.title = interactor.title()
        titleView.sizeToFit()
    }

    private func updateProgressView(animated: Bool = false) {
        guard showsProgressView, let goalPlan = goalPlan else {
            return
        }

        let color = goalPlan.color ?? GoalConfig.goalPlanDefaultColor
        progressView.barForeColor = color
        progressView.barBackColor = color.withAlphaComponent(0.2)
        progressView.setProgress(goalPlan.progress, animated: animated)
    }

    // MARK: - GoalPlanInteractorObserver

    func goalPlanInteractorDidChangeGoalInfo(_ interactor: GoalPlanInteractor) {
        updateGoalInfo(animated: true)
    }

    func goalPlanInteractorDidChangeReviewCount(_ interactor: GoalPlanInteractor) {
        updateSegmentedMenuItem(for: .review)
    }

    func goalPlanInteractorDidChangeTaskCount(_ interactor: GoalPlanInteractor) {
        updateSegmentedMenuItem(for: .task)
    }

    func goalPlanInteractorDidDeleteGoalPlan(_ interactor: GoalPlanInteractor) {
        
    }
    
    // MARK: - Event Response

    /// 点击更多
    @objc func clickMore(_ button: UIButton) {
        guard let config = self.interactor.planOptionConfig() else {
            return
        }

        let optionMenuController = GoalPlanOptionMenuController(config: config)
        optionMenuController.didSelectPlanOption = { [weak self] option in
            self?.selectGoalPlanOption(option)
        }

        optionMenuController.didSelectGroupType = { [weak self] groupType in
            self?.selectGroupType(groupType)
        }

        optionMenuController.didSelectSortType = { [weak self] sortType in
            self?.selectSortType(sortType)
        }

        optionMenuController.didSelectSortOrder = { [weak self] sortOrder in
            self?.selectSortOrder(sortOrder)
        }

        let menuItems = optionMenuController.menuItems()
        let menuView = TPLevelMenuPopoverView(menuItems: menuItems)
        let sourceRect = CGRect(x: moreButton.bounds.maxX,
                                y: moreButton.bounds.maxY,
                                size: .zero)
        menuView.show(from: moreButton,
                      sourceRect: sourceRect,
                      isCovered: false,
                      preferredPosition: .bottomLeft)
    }

    /// 点击添加目标任务（子类可重写以适配收件箱等场景）
    func handleAddTask() {
        TPImpactFeedback.impactWithLightStyle()
        guard let goalPlan = goalPlan else {
            return
        }

        GoalPresenter.createNewGoalTask(in: goalPlan)
    }

    func canAddGoal() -> Bool {
        return true
    }

    // MARK: - List Options

    /// 所属目标计划（收件箱配置下为 nil）
    var goalPlan: GoalPlan? {
        return (interactor.configuration as? GoalPlanConfiguration)?.goalPlan
    }

    func selectGoalPlanOption(_ option: GoalPlanOption) {
        guard let goalPlan = goalPlan else {
            return
        }

        let processor = GoalPlanMenuProcessor()
        switch option {
        case .edit:
            processor.performMenuAction(.edit, for: goalPlan)
        case .delete:
            processor.performMenuAction(.delete, for: goalPlan)
        default:
            break
        }
    }

    private func selectGroupType(_ groupType: GoalTaskGroupType) {
        interactor.setGroupType(groupType)
    }

    private func selectSortType(_ sortType: TodoSortType) {
        interactor.setSortType(sortType)
    }

    private func selectSortOrder(_ sortOrder: TodoSortOrder) {
        interactor.setSortOrder(sortOrder)
    }
}


// MARK: - 收件箱
/// 收件箱详情视图控制器（展示未归属任何目标计划的目标任务）
class GoalInboxViewController: GoalDetailViewController {

    /// 收件箱不显示顶部进度条
    override var showsProgressView: Bool {
        return false
    }

    /// 收件箱仅展示任务列表
    override var detailContentTypes: [GoalDetailContentType] {
        return [.task]
    }

    /// 在收件箱中创建目标任务
    override func handleAddTask() {
        TPImpactFeedback.impactWithLightStyle()
        GoalPresenter.createNewInboxGoalTask()
    }
}
