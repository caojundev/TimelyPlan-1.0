//
//  GoalHomeViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/8/30.
//

import Foundation
import UIKit

class GoalHomeViewController: TPViewController,
                              TPSidebarContent,
                              GoalPlanListViewDelegate {
    struct Config {
        /// 添加视图按钮
        static let addViewSize = CGSize(width: 50.0, height: 50.0)
        /// 添加视图边界间距
        static let addViewMargins = UIEdgeInsets(top: 10.0, left: 0.0, bottom: 10.0, right: 20.0)
        /// 收件箱按钮尺寸
        static let inboxViewSize = CGSize(width: 50.0, height: 50.0)
        /// 收件箱按钮边界间距
        static let inboxViewMargins = UIEdgeInsets(top: 10.0, left: 20.0, bottom: 10.0, right: 0.0)
        /// 筛选视图高度
        static let filterViewHeight: CGFloat = 40.0
    }
    
    /// 侧边栏控制器
    var sidebarController: SidebarController?
    
    /// 详情协调器
    private let detailCoordinator: GoalDetailCoordinator?
    
    /// 目标计划视图模型
    private let viewModel = GoalPlanViewModel()
    
    /// 更多菜单按钮
    private lazy var moreBarButtonItem: GoalMoreBarButtonItem = {
        let item = GoalMoreBarButtonItem()
        item.didSelectType = { [weak self] type in
            self?.performMoreMenuAction(type)
        }
        
        return item
    }()
    
    /// 添加视图
    private var addView: TPAddView?
    
    /// 收件箱按钮
    private lazy var inboxButton: TPImageButton = {
        let button = TPImageButton()
        button.normalImage = resGetImage("todo_list_inbox_24")
        button.cornerRadius = .greatestFiniteMagnitude
        button.borderWidth = 1.0
        button.imageSize = .mini
        button.normalBackgroundColor = .secondarySystemGroupedBackground
        button.normalBorderColor = UIColor.lightGray.withAlphaComponent(0.25)
        button.normalImageColor = .label
        button.addTarget(self, action: #selector(clickInbox(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 目标计划列表视图
    lazy var listView: GoalPlanListView = {
        let listView = GoalPlanListView(frame: .zero)
        listView.delegate = self
        listView.isReorderEnabled = true
        listView.placeholderProvider = viewModel.placeholderProvider
        return listView
    }()
    
    /// 筛选视图
    lazy var filterView: GoalPlanFilterView = {
        let filterView = GoalPlanFilterView(frame: .zero)
        filterView.didSelectFilterType = { [weak self] type in
            self?.selectFilterType(type)
        }
        
        /// 展示各筛选类型的目标计划数目
        filterView.countProvider = { [weak self] filterType in
            return self?.viewModel.numberOfGoalPlans(for: filterType) ?? 0
        }
        
        return filterView
    }()
    
    init(detailCoordinator: GoalDetailCoordinator? = nil) {
        self.detailCoordinator = detailCoordinator
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.detailCoordinator = nil
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = resGetString("Goal")
        navigationItem.leftBarButtonItem = sidebarController?.newMenuButtonItem()
        navigationItem.rightBarButtonItems = [moreBarButtonItem]
        setupFilterView()
        setupListView()
        setupAddView()
        setupInboxButton()
        
        self.viewModel.goalPlansDidChange = { [weak self] change in
            self?.goalPlansChanged(change)
        }
        self.viewModel.filterTypeDidChange = { [weak self] in
            self?.reloadFilteredGoalPlans()
        }
        self.viewModel.loadGoalPlans()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        listView.reloadDataIfNeeded()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        layoutAddView()
        layoutInboxButton()
        layoutFilterView()
        layoutListView()
    }
    
    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }
    
    override var themeNavigationBarBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }
    
    // MARK: - 筛选视图
    private func setupFilterView() {
        view.addSubview(filterView)
    }
    
    private func layoutFilterView() {
        let layoutFrame = view.safeAreaFrame()
        filterView.frame = CGRect(x: layoutFrame.minX,
                                  y: layoutFrame.minY,
                                  width: layoutFrame.width,
                                  height: Config.filterViewHeight)
    }
    
    // MARK: - 添加视图
    private func setupAddView() {
        if canAddGoal() {
            let addView = TPAddView()
            addView.normalBackgroundColor = .primary
            addView.didClickAdd = { [weak self] _ in
                self?.clickAddGoal()
            }
            
            self.addView = addView
            self.view.insertSubview(addView, at: 999)
        }
    }
    
    private func layoutAddView() {
        let layoutFrame = view.safeAreaFrame()
        if let addView = addView {
            addView.size = Config.addViewSize
            addView.bottom = layoutFrame.maxY - Config.addViewMargins.bottom
            addView.right = layoutFrame.maxX - Config.addViewMargins.right
        }
    }
    
    // MARK: - 收件箱视图
    private func setupInboxButton() {
        view.addSubview(inboxButton)
    }
    
    private func layoutInboxButton() {
        let layoutFrame = view.safeAreaFrame()
        inboxButton.size = Config.inboxViewSize
        inboxButton.left = layoutFrame.minX + Config.inboxViewMargins.left
        inboxButton.bottom = layoutFrame.maxY - Config.inboxViewMargins.bottom
    }
    
    // MARK: - 列表视图
    private func setupListView() {
        view.addSubview(listView)
        listView.reloadData()
    }
    
    private func layoutListView() {
        let layoutFrame = view.safeAreaFrame()
        let top = filterView.frame.maxY
        listView.frame = CGRect(x: layoutFrame.minX,
                                y: top,
                                width: layoutFrame.width,
                                height: max(0.0, layoutFrame.maxY - top))
        let insetBottom = layoutFrame.maxY - (addView?.top ?? layoutFrame.maxY)
        listView.contentInset = UIEdgeInsets(top: 0.0,
                                             left: 0.0,
                                             bottom: max(insetBottom, 0.0),
                                             right: 0.0)
    }
    
    /// 加载并刷新目标计划
    private func reloadGoalPlans() {
        let group = GoalPlanGroup(identifier: "GoalPlanGroup")
        group.goalPlans = viewModel.filteredGoalPlans()
        listView.groups = [group]
        listView.performUpdate()
    }
    
    /// 按筛选结果刷新目标计划
    private func reloadFilteredGoalPlans() {
        /// 非“所有”状态下不允许拖拽排序，避免破坏原始顺序
        listView.isReorderEnabled = viewModel.filterType == .all
        reloadGoalPlans()
    }
    
    /// 选择筛选类型
    private func selectFilterType(_ filterType: GoalPlanFilterType) {
        viewModel.updateFilterType(filterType)
    }
    
    /// 处理目标计划变更
    private func goalPlansChanged(_ change: GoalPlanListChange?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                return
            }
            
            self.reloadGoalPlans()
            /// 目标计划数目随数据变化，刷新筛选视图
            self.filterView.reloadData()
            
            var revealGoalPlan: GoalPlan?
            if let change = change {
                switch change {
                case .create(let goalPlan):
                    revealGoalPlan = goalPlan
                    
                case let .update(goalPlan, planChange):
                    /// 仅进度改变时不滚动定位，其它改变仍定位到对应目标
                    if planChange?.isProgress != true {
                        revealGoalPlan = goalPlan
                    }
                }
            }
            
            if let revealGoalPlan = revealGoalPlan {
                self.listView.revealItem(revealGoalPlan, autoScroll: true)
            }
        }
    }
    
    // MARK: - Event Response
    /// 执行更多菜单操作
    func performMoreMenuAction(_ type: GoalMoreMenuType) {
        switch type {
        case .archived:
            GoalPresenter.showArchived()
            break
        case .settings:
            GoalPresenter.showSetting()
            break
        }
    }
    
    /// 点击添加目标
    private func clickAddGoal() {
        TPImpactFeedback.impactWithLightStyle()
        GoalPresenter.createNewGoalPlan()
    }
    
    /// 点击收件箱
    @objc private func clickInbox(_ button: UIButton) {
        TPImpactFeedback.impactWithSoftStyle()
        detailCoordinator?.showInboxDetail()
    }
    
    func canAddGoal() -> Bool {
        return true
    }
    
    // MARK: - GoalPlanListViewDelegate
    func groupCollectionView(_ collectionView: TPGroupCollectionView, didSelectItemAt indexPath: IndexPath) {
        TPImpactFeedback.impactWithSoftStyle()
        if let goalPlan = collectionView.item(at: indexPath) as? GoalPlan {
            detailCoordinator?.showDetail(for: goalPlan)
        }
    }
    
    func goalPlanListView(_ listView: GoalPlanListView, moveItemAt sourceIndexPath: IndexPath, to targetIndexPath: IndexPath) {
        guard let goalPlans = listView.items(for: targetIndexPath.section) as? [GoalPlan] else {
            return
        }
        
        GoalRepository.reorderGoalPlan(in: goalPlans,
                                       fromIndex: sourceIndexPath.item,
                                       toIndex: targetIndexPath.item)
    }
    
    func goalPlanListViewHandleRefresh(_ listView: GoalPlanListView) {
        self.viewModel.setNeedsRefresh()
        self.viewModel.loadGoalPlans()
    }
}
