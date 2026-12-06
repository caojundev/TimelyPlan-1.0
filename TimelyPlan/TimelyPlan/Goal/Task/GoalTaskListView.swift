//
//  GoalTaskListView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/9/2.
//

import Foundation
import UIKit

protocol GoalTaskListViewDelegate: AnyObject {
    
    /// 通知列表选中目标任务
    func goalTaskListView(_ listView: GoalTaskListView, didSelectGoalTask goalTask: GoalTask)
    
    /// 点击目标任务的更多按钮
    func goalTaskListView(_ listView: GoalTaskListView,
                          didClickMoreForTask goalTask: GoalTask,
                          sourceView: UIView)
    
    /// 点击目标任务复选框
    func goalTaskListView(_ listView: GoalTaskListView,
                          didClickCheckboxForTask goalTask: GoalTask)
    
    /// 处理下拉刷新
    func goalTaskListViewHandleRefresh(_ listView: GoalTaskListView)
}

extension GoalTaskListViewDelegate {
    
    func goalTaskListView(_ listView: GoalTaskListView,
                          didClickMoreForTask goalTask: GoalTask,
                          sourceView: UIView) {}
    
    func goalTaskListView(_ listView: GoalTaskListView,
                          didClickCheckboxForTask goalTask: GoalTask) {}
}

class GoalTaskListView: UIView,
                        TPCollectionViewAdapterDataSource,
                        TPCollectionViewAdapterDelegate,
                        GoalTaskPageCheckCellDelegate,
                        GoalTaskListHeaderViewDelegate {
    
    struct Config {
        /// 区块头高度
        static let headerHeight = 44.0
        /// 区块内间距
        static let sectionInset = UIEdgeInsets(top: 4.0, left: 15.0, bottom: 12.0, right: 15.0)
        /// 行间距
        static let lineSpacing = 8.0
    }
    
    /// 代理对象
    weak var delegate: GoalTaskListViewDelegate?
    
    /// 目标任务分组数组
    var groups: [GoalTaskGroup]?
    
    /// 分组是否展开的状态
    var expansionStates: ExpansionStateProviding?
    
    /// 内容间距
    var contentInset: UIEdgeInsets? {
        didSet {
            collectionView.contentInset = contentInset ?? .zero
        }
    }
    
    /// 占位视图提供者
    var placeholderProvider: TPPlaceholderProviding? {
        didSet {
            updatePlaceholderView()
        }
    }
    
    /// 获取区块头视图对应的分区
    var scrollView: UIScrollView {
        return collectionView
    }
    
    /// 布局管理器
    private let layoutManager = GoalTaskLayoutManager()
    
    /// 适配器
    private let adapter = TPCollectionViewAdapter()
    
    /// 下拉刷新控件
    private(set) var refreshControl: UIRefreshControl?
    
    /// 布局对象
    private lazy var collectionViewLayout: UICollectionViewFlowLayout = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = Config.lineSpacing
        layout.sectionInset = Config.sectionInset
        return layout
    }()
    
    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: bounds, collectionViewLayout: collectionViewLayout)
        collectionView.backgroundColor = .clear
        collectionView.isPrefetchingEnabled = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.shouldShowPlaceholder = { [weak self] in
            return self?.shouldShowPlaceholder() ?? false
        }
        
        return collectionView
    }()
    
    private var reloadCellWithAnimation = false
    
    
    var reorderDelegate: TPCollectionDragInsertReorderDelegate? {
        get {
            return reorder?.delegate as? TPCollectionDragInsertReorderDelegate
        }
        
        set {
            reorder?.delegate = newValue
        }
    }
    
    private var reorder: TPCollectionDragInsertReorder?

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setupSubviews()
        self.setupReorder()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupSubviews() {
        adapter.dataSource = self
        adapter.delegate = self
        adapter.collectionView = collectionView
        addSubview(collectionView)
    }
    
    private func setupReorder() {
        let reorder = TPCollectionDragInsertReorder(collectionView: collectionView)
        reorder.isEnabled = true
        self.reorder = reorder
    }
    
    /// 添加下拉刷新控件
    func addRefreshControl() {
        guard refreshControl == nil else {
            return
        }
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self,
                                 action: #selector(handleRefresh(_:)),
                                 for: .valueChanged)
        collectionView.refreshControl = refreshControl
        self.refreshControl = refreshControl
    }
    
    /// 结束刷新
    func endRefreshing() {
        refreshControl?.endRefreshing()
    }
    
    @objc private func handleRefresh(_ sender: UIRefreshControl) {
        handleRefresh()
    }
    
    /// 处理下拉刷新
    func handleRefresh() {
        delegate?.goalTaskListViewHandleRefresh(self)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        /// 宽度变化会改变单元格尺寸（iPad 分屏 / 旋转 / 窗口尺寸变化），
        /// 必须让列表重新计算并刷新可见单元格，否则会沿用旧宽度导致内容错乱
        let widthDidChange = abs(collectionView.frame.width - bounds.width) > 0.5
        collectionView.frame = bounds
        
        guard widthDidChange else {
            return
        }
        
        /// 清空按旧宽度计算出来的布局缓存
        layoutManager.removeAllLayouts()
        collectionViewLayout.invalidateLayout()
    }
    
    // MARK: - Public Methods
    /// 是否显示占位视图
    func shouldShowPlaceholder() -> Bool {
        guard adapter.objects.count > 0 else {
            return true
        }
        
        return false
    }
    
    /// 更新占位视图
    func updatePlaceholderView() {
        collectionView.placeholderView = placeholderProvider?.placeholderView()
    }
    
    /// 重新加载数据
    func reloadData() {
        layoutManager.removeAllLayouts()
        updatePlaceholderView()
        adapter.reloadData()
    }
    
    func reloadDataIfNeeded() {
        if adapter.needsReload {
            reloadData()
        }
    }
    
    /// 更新列表
    func performUpdate(animated: Bool = false) {
        reloadCellWithAnimation = animated
        layoutManager.removeAllLayouts()
        updatePlaceholderView()
        adapter.performUpdate()
        reloadCellWithAnimation = false
    }
    
    /// 获取指定索引处的目标任务
    func goalTask(at indexPath: IndexPath) -> GoalTask? {
        return adapter.item(at: indexPath) as? GoalTask
    }
    
    /// 获取指定区块的分组
    func group(in section: Int) -> GoalTaskGroup? {
        return adapter.object(at: section) as? GoalTaskGroup
    }
    
    /// 聚焦显示目标任务
    func revealGoalTask(_ goalTask: GoalTask,
                        at scrollPosition: UICollectionView.ScrollPosition = .top,
                        autoScroll: Bool = true) {
        adapter.revealItem(goalTask, at: scrollPosition, autoScroll: autoScroll)
    }
    
    /// 目标任务数值进度变化时，在对应单元格的复选框上方展示差值浮层（+N / -N）
    func updateProgressChange(_ change: GoalTaskChange, for task: GoalTask) {
        guard case let .progress(oldValue, newValue) = change,
              let cell = adapter.cellForItem(task) as? GoalTaskPageCheckCell else {
            return
        }
        
        let difference = newValue - oldValue
        let message = (difference >= 0 ? "+" : "") + "\(difference)"
        TPTextPopUp.showText(message,
                             color: task.color ?? GoalTask.defaultColor,
                             font: BOLD_SMALL_SYSTEM_FONT,
                             fromView: cell.checkbox,
                             containerView: self)
    }
    
    func moveItem(at fromIndexPath: IndexPath, to toIndexPath: IndexPath) {
        adapter.moveItem(at: fromIndexPath, to: toIndexPath)
    }
    
    // MARK: - TPCollectionViewAdapterDataSource
    func sectionObjects(for adapter: TPCollectionViewAdapter) -> [ListDiffable]? {
        return groups
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, itemsForSectionObject sectionObject: ListDiffable) -> [ListDiffable]? {
        guard let group = sectionObject as? GoalTaskGroup else {
            return nil
        }
        
        guard isExpanded(group: group) else {
            return nil
        }
        
        return group.goalTasks
    }
    
    // MARK: - TPCollectionViewAdapterDelegate
    func adapter(_ adapter: TPCollectionViewAdapter, didSelectItemAt indexPath: IndexPath) {
        TPImpactFeedback.impactWithSoftStyle()
        guard let goalTask = goalTask(at: indexPath) else {
            return
        }
        
        delegate?.goalTaskListView(self, didSelectGoalTask: goalTask)
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, classForCellAt indexPath: IndexPath) -> AnyClass? {
        return GoalTaskPageCheckCell.self
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, didDequeCell cell: UICollectionViewCell, at indexPath: IndexPath) {
        guard let cell = cell as? GoalTaskPageCheckCell, let goalTask = goalTask(at: indexPath) else {
            return
        }
        
        cell.delegate = self
        cell.layout = layout(for: goalTask)
        cell.reloadData(animated: reloadCellWithAnimation)
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard let goalTask = goalTask(at: indexPath) else {
            return .zero
        }
        
        let layout = layout(for: goalTask)
        return layout.size
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, insetForSectionAt section: Int) -> UIEdgeInsets {
        return Config.sectionInset
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, lineSpacingForSectionAt section: Int) -> CGFloat {
        return Config.lineSpacing
    }
    
    // MARK: - Header Footer
    func adapter(_ adapter: TPCollectionViewAdapter, classForHeaderInSection section: Int) -> AnyClass? {
        return GoalTaskListHeaderView.self
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, sizeForHeaderInSection section: Int) -> CGSize {
        let collectionSize = adapter.collectionViewSize()
        return CGSize(width: collectionSize.width, height: Config.headerHeight)
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, didDequeHeader headerView: UICollectionReusableView, inSection section: Int) {
        guard let headerView = headerView as? GoalTaskListHeaderView,
              let group = self.group(in: section) else {
            return
        }
        
        headerView.section = section
        headerView.padding = UIEdgeInsets(horizontal: 16.0)
        headerView.delegate = self
        headerView.title = group.title
        headerView.count = group.goalTasks?.count ?? 0
        let isExpanded = isExpanded(group: group)
        headerView.setExpanded(isExpanded, animated: false)
    }
    
    func adapter(_ adapter: TPCollectionViewAdapter, sizeForFooterInSection section: Int) -> CGSize {
        return .zero
    }
    
    // MARK: - GoalTaskListHeaderViewDelegate
    func isExpandedGoalTaskListHeaderView(_ headerView: GoalTaskListHeaderView) -> Bool {
        guard let group = group(of: headerView) else {
            return true
        }
        
        return isExpanded(group: group)
    }
    
    func goalTaskListHeaderView(_ headerView: GoalTaskListHeaderView, canToggleExpandStateTo isExpanded: Bool) -> Bool {
        return true
    }
    
    func goalTaskListHeaderView(_ headerView: GoalTaskListHeaderView, didToggleExpand isExpanded: Bool) {
        guard let group = group(of: headerView) else {
            return
        }
        
        setExpanded(isExpanded, for: group)
        adapter.performSectionUpdate(forSectionObject: group)
    }
    
    // MARK: - GoalTaskPageCheckCellDelegate
    func goalTaskPageCheckCellDidClickCheckbox(_ cell: GoalTaskPageCheckCell) {
        guard let goalTask = cell.goalTask else {
            return
        }
        
        delegate?.goalTaskListView(self, didClickCheckboxForTask: goalTask)
    }
    
    func goalTaskPageCheckCellDidClickMore(_ cell: GoalTaskPageCheckCell) {
        guard let goalTask = cell.goalTask else {
            return
        }
        
        delegate?.goalTaskListView(self,
                                   didClickMoreForTask: goalTask,
                                   sourceView: cell.moreButton)
    }
    
    // MARK: - Helpers
    /// 获取目标任务对应的布局
    private func layout(for goalTask: GoalTask) -> GoalTaskInfoLayout {
        let collectionSize = adapter.collectionViewSize()
        layoutManager.width = collectionSize.width - Config.sectionInset.horizontalLength
        return layoutManager.layout(for: goalTask)
    }
    
    /// 分组是否展开
    func isExpanded(group: GoalTaskGroup) -> Bool {
        guard let expansionStates = expansionStates else {
            return true
        }

        return expansionStates.isExpanded(group)
    }
    
    /// 设置分组的展开状态
    func setExpanded(_ isExpanded: Bool, for group: GoalTaskGroup) {
        expansionStates?.setExpended(isExpanded, for: group)
    }

    /// 获取区块头视图对应的分组
    private func group(of headerView: GoalTaskListHeaderView) -> GoalTaskGroup? {
        guard headerView.section >= 0 else {
            return nil
        }
        
        return group(in: headerView.section)
    }
}
