//
//  WSHabitSelectedConfigViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/26.
//

import Foundation
import UIKit

// MARK: - 配置

/// 习惯·小·自选的配置
struct WSHabitSelectedConfiguration: Codable {
    
    /// 用户选择的习惯任务标识
    var taskIdentifier: String?
}

/// 习惯·小·自选的配置界面，用于选择要展示的习惯任务
class WSHabitSelectedConfigViewController: WSPluginConfigViewController,
                                                TaskBindViewControllerDelegate {
    /// 当前配置
    private lazy var config: WSHabitSelectedConfiguration = {
        return configuration(as: WSHabitSelectedConfiguration.self)
            ?? WSHabitSelectedConfiguration()
    }()
    
    /// 已选中的任务特征值。用于列表展示选中勾选
    private lazy var selectedFeature: TaskFeature? = {
        guard let identifier = config.taskIdentifier,
              let task = HabitRepository.activeTasks().first(where: { $0.identifier == identifier }) else {
            return nil
        }
        
        return task.feature
    }()
    
    /// 习惯任务选择列表
    private lazy var bindViewController: HabitTaskBindViewController = {
        let viewController = HabitTaskBindViewController(selectedFeature: selectedFeature)
        viewController.delegate = self
        return viewController
    }()
    
    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("Select Habit")
        contentViewController = bindViewController
    }
    
    // MARK: - 选择
    /// 记录用户选择的习惯任务，点击完成时保存
    private func selectTask(_ task: HabitTask) {
        var config = self.config
        config.taskIdentifier = task.identifier
        self.config = config
        updateConfiguration(config)
    }
    
    // MARK: - TaskBindViewControllerDelegate
    func taskBindViewController(_ viewController: UIViewController, didSelectTask task: TaskRepresentable) {
        guard let task = task as? HabitTask else {
            return
        }
        
        selectTask(task)
    }
}

// MARK: - 多选配置

/// 习惯·多选组件的配置
struct WSHabitSelectedTasksConfiguration: Codable {
    
    /// 用户选择的习惯任务标识，顺序即组件内的展示顺序
    var taskIdentifiers: [String] = []
}

// MARK: - 多选列表

/// 习惯任务多选列表。
///
/// 列表展示全部活动中的习惯任务，点击切换选中状态，超出上限的选择会被忽略；
/// 底部标签展示已选数量与上限，选择顺序即组件内的展示顺序。
class WSHabitTaskMultiSelectionViewController: TPViewController,
                                              TPGroupTableViewDelegate {
    
    /// 选择变化回调，按选择顺序返回习惯任务标识
    var didChangeSelection: (([String]) -> Void)?
    
    /// 已选习惯任务标识，保持选择顺序
    private(set) var selectedIdentifiers: [String]
    
    /// 最多可选择的习惯任务数量
    private let maximumSelectionCount: Int
    
    /// 分组标识
    private let groupIdentifier = "WSHabitTaskMultiSelectionGroup"
    
    /// 选中数量标签高度
    private let selectionCountLabelHeight: CGFloat = 36.0
    
    /// 单元格样式
    private lazy var cellStyle: TPTableCellStyle = {
        let style = TPTableCellStyle()
        style.backgroundColor = .secondarySystemGroupedBackground
        style.selectedBackgroundColor = .tertiarySystemFill
        return style
    }()
    
    /// 习惯任务列表视图
    private lazy var listView: TPGroupTableView = {
        let view = TPGroupTableView(frame: .zero, style: .insetGrouped)
        view.delegate = self
        return view
    }()
    
    /// 选中数量标签
    private lazy var selectionCountLabel: TPLabel = {
        let label = TPLabel()
        label.font = .boldSystemFont(ofSize: 11.0)
        label.numberOfLines = 2
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.backgroundColor = themeBackgroundColor
        label.edgeInsets = UIEdgeInsets(horizontal: 16.0, top: 4.0)
        return label
    }()
    
    /// 数据源
    private let viewModel = HabitActiveTaskViewModel()
    
    init(selectedIdentifiers: [String], maximumSelectionCount: Int) {
        let maximumCount = max(maximumSelectionCount, 1)
        self.maximumSelectionCount = maximumCount
        /// 旧配置可能超出上限，进入选择界面时按上限截断
        self.selectedIdentifiers = Array(selectedIdentifiers.prefix(maximumCount))
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(listView)
        view.addSubview(selectionCountLabel)
        selectionCountLabel.addSeparator(position: .top)
        
        listView.placeholderProvider = viewModel.placeholderProvider
        
        viewModel.tasksDidChange = { [weak self] _ in
            self?.tasksChanged()
        }
        
        updateSelectionCount()
        viewModel.loadTasks()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        
        /// 选中数量标签位于底部，列表相应缩短
        var listFrame = view.bounds
        listFrame.size.height = max(listFrame.height - selectionCountLabelHeight, 0.0)
        listView.frame = listFrame
        selectionCountLabel.frame = CGRect(x: 0.0,
                                           y: listFrame.maxY,
                                           width: view.width,
                                           height: selectionCountLabelHeight)
    }
    
    override var themeBackgroundColor: UIColor? {
        return .systemGroupedBackground
    }
    
    // MARK: - 数据
    /// 习惯任务变化
    private func tasksChanged() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                return
            }
            
            /// 已删除或归档的习惯不再保留在选择列表中
            let validIdentifiers = Set((self.viewModel.tasks ?? []).map { $0.identifier })
            let filteredIdentifiers = self.selectedIdentifiers.filter { validIdentifiers.contains($0) }
            if filteredIdentifiers != self.selectedIdentifiers {
                self.selectedIdentifiers = filteredIdentifiers
                self.didChangeSelection?(filteredIdentifiers)
            }
            
            self.updateSelectionCount()
            self.reloadList()
        }
    }
    
    /// 刷新列表
    private func reloadList() {
        let group = HabitTaskGroup(identifier: groupIdentifier)
        group.tasks = viewModel.tasks
        listView.groups = [group]
        listView.reloadData()
    }
    
    // MARK: - 选中数量
    /// 更新已选数量与上限提示
    private func updateSelectionCount() {
        let countText = String(format: resGetString("%ld selected"), selectedIdentifiers.count)
        let maximumText = String(format: resGetString("Up to %ld"), maximumSelectionCount)
        selectionCountLabel.text = "\(countText) · \(maximumText)"
    }
    
    // MARK: - TPGroupTableViewDelegate
    func groupTableView(_ tableView: TPGroupTableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 68.0
    }
    
    func groupTableView(_ tableView: TPGroupTableView, classForCellAt indexPath: IndexPath) -> AnyClass? {
        return HabitTaskBindCell.self
    }
    
    func groupTableView(_ tableView: TPGroupTableView, didDequeCell cell: UITableViewCell, at indexPath: IndexPath) {
        guard let cell = cell as? HabitTaskBindCell else {
            return
        }
        
        cell.style = cellStyle
        cell.habitTask = tableView.item(at: indexPath) as? HabitTask
    }
    
    func groupTableView(_ tableView: TPGroupTableView, shouldShowCheckmarkForRowAt indexPath: IndexPath) -> Bool {
        guard let task = tableView.item(at: indexPath) as? HabitTask else {
            return false
        }
        
        return selectedIdentifiers.contains(task.identifier)
    }
    
    func groupTableView(_ tableView: TPGroupTableView, didSelectRowAt indexPath: IndexPath) {
        guard let task = tableView.item(at: indexPath) as? HabitTask else {
            return
        }
        
        if let index = selectedIdentifiers.firstIndex(of: task.identifier) {
            selectedIdentifiers.remove(at: index)
            TPImpactFeedback.impactWithSoftStyle()
        } else {
            /// 超出上限时不再加入，给出重一点的反馈
            guard selectedIdentifiers.count < maximumSelectionCount else {
                TPImpactFeedback.impactWithRigidStyle()
                return
            }
            
            selectedIdentifiers.append(task.identifier)
            TPImpactFeedback.impactWithSoftStyle()
        }
        
        tableView.updateCheckmarks()
        updateSelectionCount()
        didChangeSelection?(selectedIdentifiers)
    }
}

// MARK: - 多选配置界面

/// 习惯任务多选组件的配置界面，用于选择要展示的习惯任务。
///
/// 最多可选择与组件展示条数相同的数目；配置在点击完成时保存，
/// 配置过程中的编辑不会实时反馈到组件。
class WSHabitSelectedTasksConfigViewController: WSPluginConfigViewController {
    
    /// 最多可选择的习惯任务数量
    private let maximumSelectionCount: Int
    
    /// 当前配置
    private lazy var config: WSHabitSelectedTasksConfiguration = {
        return configuration(as: WSHabitSelectedTasksConfiguration.self)
            ?? WSHabitSelectedTasksConfiguration()
    }()
    
    /// 习惯任务多选列表
    private lazy var selectionViewController: WSHabitTaskMultiSelectionViewController = {
        let viewController = WSHabitTaskMultiSelectionViewController(selectedIdentifiers: config.taskIdentifiers,
                                                                    maximumSelectionCount: maximumSelectionCount)
        viewController.didChangeSelection = { [weak self] identifiers in
            self?.updateSelectedTasks(identifiers)
        }
        return viewController
    }()
    
    init(plugin: WSPlugin, maximumSelectionCount: Int) {
        self.maximumSelectionCount = max(maximumSelectionCount, 1)
        super.init(plugin: plugin)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = resGetString("Select Habits")
        contentViewController = selectionViewController
    }
    
    // MARK: - 选择
    /// 记录用户选择的习惯任务，点击完成时保存
    private func updateSelectedTasks(_ identifiers: [String]) {
        var config = self.config
        config.taskIdentifiers = identifiers
        self.config = config
        updateConfiguration(config)
    }
}
