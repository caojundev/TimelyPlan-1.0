//
//  WSHabitTaskContentInteractor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/26.
//

import Foundation

// MARK: - 内容交互器

/// 习惯任务组件的内容交互器。
///
/// 按配置中选择的顺序异步读取今日的习惯记录（未选择的习惯不展示），
/// 换算成行数据后下发；任务与记录变化时重新取数，跨天刷新由基类的零点监听统一处理。
class WSHabitTaskContentInteractor: WSHabitPluginContentInteractor {
    
    /// 最多展示的习惯任务数目
    private let maximumItemCount: Int
    
    init(plugin: WSPlugin, context: WSPluginContext, maximumItemCount: Int) {
        self.maximumItemCount = maximumItemCount
        super.init(plugin: plugin, context: context)
    }
    
    /// 配置中选择的习惯任务标识，按选择顺序排列
    private var selectedIdentifiers: [String] {
        return plugin.configuration(as: WSHabitSelectedTasksConfiguration.self)?.taskIdentifiers ?? []
    }
    
    // MARK: - 取数
    /// 按选择顺序异步读取今日的习惯记录，最多取 `maximumItemCount` 个
    override func fetchDataItem(completion: @escaping (WSPluginDataItem?) -> Void) {
        let identifiers = Array(selectedIdentifiers.prefix(maximumItemCount))
        guard !identifiers.isEmpty else {
            /// 用户未选择习惯时交给空白内容视图
            completion(nil)
            return
        }
        
        HabitRepository.fetchPeriodItems(for: identifiers, on: Date(), includeSamples: false) { periodItems in
            let periodItems = periodItems ?? []
            guard !periodItems.isEmpty else {
                completion(nil)
                return
            }
            
            let items = periodItems.prefix(self.maximumItemCount).map { WSHabitTaskDataItem(periodItem: $0) }
            completion(WSHabitTasksDataItem(items: items))
        }
    }
    
    // MARK: - 主操作
    /// 点击习惯任务：打开该习惯动作菜单
    override func performAction(with dataItem: WSPluginDataItem) {
        guard let dataItem = dataItem as? WSHabitTaskDataItem,
              let task = HabitRepository.getTask(with: dataItem.taskIdentifier) else {
            return
        }
        
        let date = dataItem.date
        let periodItem = HabitRepository.getPeriodItem(for: task, on: date)
        HabitDayMenuPresenter.showSheetMenu(for: periodItem, on: date)
    }
    
    // MARK: - 预览数据
    /// 画廊预览数据：固定展示几个示例习惯，不受用户数据影响，条数与真实展示一致
    override func previewDataItem() -> WSPluginDataItem? {
        let examples: [WSHabitTaskPreview] = [
            WSHabitTaskPreview(title: resGetString("Workout"),
                               emoji: "🏃",
                               colorHex: 0xFF375F,
                               completed: 3,
                               target: 3,
                               status: .completed),
            WSHabitTaskPreview(title: resGetString("Meditation"),
                               emoji: "🧘",
                               colorHex: 0xAF52DE,
                               completed: 0,
                               target: 2,
                               status: .notStarted),
            WSHabitTaskPreview(title: resGetString("Study"),
                               emoji: "📚",
                               colorHex: 0x0A84FF,
                               completed: 1,
                               target: 2,
                               status: .inProgress),
            WSHabitTaskPreview(title: resGetString("Deep Work"),
                               emoji: "🧠",
                               colorHex: 0x5E5CE6,
                               completed: 3,
                               target: 4,
                               status: .inProgress),
            WSHabitTaskPreview(title: resGetString("Planning"),
                               emoji: "🗓",
                               colorHex: 0xFF9500,
                               completed: 0,
                               target: 1,
                               status: .notStarted),
            WSHabitTaskPreview(title: resGetString("Reading"),
                               emoji: "📖",
                               colorHex: 0xFF9F0A,
                               completed: 1,
                               target: 1,
                               status: .completed),
            WSHabitTaskPreview(title: resGetString("Writing"),
                               emoji: "✍️",
                               colorHex: 0x34C759,
                               completed: 1,
                               target: 2,
                               status: .inProgress),
            WSHabitTaskPreview(title: resGetString("Coffee Break"),
                               emoji: "☕️",
                               colorHex: 0x8E8E93,
                               completed: 1,
                               target: 1,
                               status: .completed)
        ]
        
        let date = Date()
        let items: [WSHabitTaskDataItem] = examples.prefix(maximumItemCount).map { example -> WSHabitTaskDataItem in
            let subtitle = "\(example.completed)/\(example.target) \(resGetString("Times"))"
            return WSHabitTaskDataItem(taskIdentifier: "preview.\(example.title)",
                                       date: date,
                                       title: example.title,
                                       subtitle: subtitle,
                                       color: Color(example.colorHex),
                                       icon: TPIcon(text: example.emoji),
                                       progress: CGFloat(example.completed) / CGFloat(max(example.target, 1)),
                                       status: example.status)
        }
        
        return WSHabitTasksDataItem(items: items)
    }
}

// MARK: - 预览示例

/// 画廊预览使用的示例习惯。
private struct WSHabitTaskPreview {
    
    /// 示例名称
    let title: String
    
    /// 示例图标
    let emoji: String
    
    /// 示例颜色
    let colorHex: UInt64
    
    /// 已完成量
    let completed: Int
    
    /// 目标量
    let target: Int
    
    /// 任务状态
    let status: HabitTaskStatus
}
