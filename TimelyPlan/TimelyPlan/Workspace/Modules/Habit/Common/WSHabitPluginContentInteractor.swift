//
//  WSHabitPluginContentInteractor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/27.
//

import Foundation

// MARK: - 内容交互器基类

/// 习惯组件的内容交互器基类。
///
/// 统一注册习惯数据观察者：任务、记录任意变化都重新取数；
/// 子类只需实现取数与交互。
class WSHabitPluginContentInteractor: WSPluginContentInteractor,
                                     HabitTaskProcessorDelegate,
                                     HabitRecordProcessorDelegate {
    
    override init(plugin: WSPlugin, context: WSPluginContext) {
        super.init(plugin: plugin, context: context)
        
        /// 观察者由数据仓库弱引用持有，无需手动移除
        HabitRepository.addUpdater(self, for: .all)
    }
    
    // MARK: - HabitTaskProcessorDelegate
    /// 远程任务变更无法比对，保守地重新取数
    func didChangeRemoteHabitTask(with results: EntityChangeResults<HabitTask>?) {
        pluginDataDidChange()
    }
    
    func didCreateHabitTask(_ task: HabitTask) {
        pluginDataDidChange()
    }
    
    func didUpdateHabitTask(_ task: HabitTask, with editingTask: HabitEditingTask) {
        pluginDataDidChange()
    }
    
    func didDeleteHabitTask(_ task: HabitTask) {
        pluginDataDidChange()
    }
    
    func didChangeArchivedState(for task: HabitTask) {
        pluginDataDidChange()
    }
    
    /// 排序变化会影响列表顺序，统一重新取数
    func didReorderTask(in tasks: [HabitTask], fromIndex: Int, toIndex: Int) {
        pluginDataDidChange()
    }
    
    // MARK: - HabitRecordProcessorDelegate
    func didChangeRemoteHabitRecord(with results: EntityChangeResults<HabitRecord>?) {
        pluginDataDidChange()
    }
    
    func didUpdateHabitRecord(_ record: HabitRecord,
                              for task: HabitTask,
                              on date: Date,
                              with change: HabitRecordChange) {
        pluginDataDidChange()
    }
    
    func didDeleteHabitRecords(for task: HabitTask?, in dateRange: DateRange) {
        pluginDataDidChange()
    }
}
