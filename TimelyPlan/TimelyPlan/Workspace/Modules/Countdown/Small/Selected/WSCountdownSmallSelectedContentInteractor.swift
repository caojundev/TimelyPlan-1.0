//
//  WSCountdownSmallSelectedContentInteractor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/11/30.
//

import Foundation

// MARK: - 内容交互器

class WSCountdownSmallSelectedContentInteractor: WSPluginContentInteractor, CountdownEventProcessorDelegate {
    
    /// 当前展示的倒数日事项
    private var selectedEvent: CountdownEvent?
    
    override init(plugin: WSPlugin, context: WSPluginContext) {
        super.init(plugin: plugin, context: context)
        CountdownRepository.addUpdater(self)
    }
    
    deinit {
        CountdownRepository.removeUpdater(self)
    }
    
    // MARK: - 取数
    /// 异步读取配置中选中的倒数日事项
    override func fetchDataItem(completion: @escaping (WSPluginDataItem?) -> Void) {
        guard let configuration = plugin.configuration(as: WSCountdownSelectedConfiguration.self),
              let eventIdentifier = configuration.eventIdentifier else {
            selectedEvent = nil
            completion(nil)
            return
        }
        
        CountdownRepository.fetchEvent(withIdentifier: eventIdentifier) { [weak self] event in
            guard let event = event else {
                self?.selectedEvent = nil
                completion(nil)
                return
            }
            
            self?.selectedEvent = event
            completion(WSCountdownDataItem(event: event))
        }
    }
    
    // MARK: - 主操作
    /// 异步读取选中的事项并打开详情
    override func performPrimaryAction() {
        guard let eventIdentifier = selectedEvent?.identifier else {
            return
        }
        
        CountdownRepository.fetchEvent(withIdentifier: eventIdentifier) { event in
            guard let event = event else {
                return
            }
            
            CountdownPresenter.showDetail(for: event)
        }
    }
    
    // MARK: - 预览数据
    /// 画廊预览数据：固定展示一个示例事项，不受用户配置影响
    override func previewDataItem() -> WSPluginDataItem? {
        let event = CountdownEvent(type: .countdown,
                                   name: resGetString("Trip Departure"),
                                   emoji: "✈️",
                                   colorHex: Color(0x09AFFF).hexString,
                                   date: CountdownDate(targetDate: Date().dateByAddingDays(26) ?? Date()),
                                   timeUnit: .days)
        return WSCountdownDataItem(event: event)
    }
    
    // MARK: - CountdownEventProcessorDelegate
    /// 远程变更：统一重新取数
    func didChangeRemoteCountdownEvent(with results: EntityChangeResults<CountdownEvent>?) {
        pluginDataDidChange()
    }
    
    func didUpdateCountdownEvent(_ event: CountdownEvent, with change: CountdownEventChange) {
        guard event.identifier == selectedEvent?.identifier else {
            return
        }
        
        pluginDataDidChange()
    }
    
    func didDeleteCountdownEvent(_ event: CountdownEvent) {
        guard event.identifier == selectedEvent?.identifier else {
            return
        }
        
        pluginDataDidChange()
    }
    
    func didArchiveCountdownEvent(_ event: CountdownEvent) {
        guard event.identifier == selectedEvent?.identifier else {
            return
        }
        
        pluginDataDidChange()
    }
    
    func didUnarchiveCountdownEvent(_ event: CountdownEvent) {
        guard event.identifier == selectedEvent?.identifier else {
            return
        }
        
        pluginDataDidChange()
    }
}
