//
//  LocalNotifiableTaskFetcher.swift
//  TimelyPlan
//
//  Created by caojun on 2026/6/25.
//

import Foundation
import UserNotifications

// MARK: - 通知任务提供者协议
protocol LocalNotifiableTaskProvider: AnyObject {

    /// 异步获取任务，通过 completion 返回
    /// - Parameter completion: 任务数组的回调（在主线程或任意线程调用均可）
    func fetchNotifiableTasks(completion: @escaping ([LocalNotifiable]) -> Void)
}

protocol LocalNotifiableTaskChangeDelegate: AnyObject {
    
    /// 通知任务发生改变时触发
    func localNotifiableTaskDidChange()
}

class LocalNotifiableTaskFetcher: LocalNotifiableTaskProvider,
                                  LocalNotifiableTaskChangeDelegate{
    
    /// 通知任务发生改变
    var onTaskChanged: (() -> Void)?
    
    // 可动态注册多个 Provider
    private var providers: [LocalNotifiableTaskProvider] = []
    
    private var todoTaskProvider = TodoNotifiableTaskProvider()

    private var habitTaskProvider = HabitNotifiableTaskProvider()

    private var focusEventProvider = FocusNotifiableEventProvider()
    
    private var goalTaskProvider = GoalNotifiableTaskProvider()
    
    private var countdownEventProvider = CountdownNotifiableEventProvider()
    
    private var appDailyEventProvider = AppDailyNotifiableEventProvider()
    
    init() {
        self.focusEventProvider.delegate = self
        self.todoTaskProvider.delegate = self
        self.habitTaskProvider.delegate = self
        self.goalTaskProvider.delegate = self
        self.countdownEventProvider.delegate = self
        self.appDailyEventProvider.delegate = self
        self.providers = [self.focusEventProvider,
                          self.todoTaskProvider,
                          self.habitTaskProvider,
                          self.goalTaskProvider,
                          self.countdownEventProvider,
                          self.appDailyEventProvider]
    }
    
    func fetchNotifiableTasks(completion: @escaping([LocalNotifiable]) -> Void) {
        var results = [LocalNotifiable]()
        /// 各 provider 的回调线程不确定，需要加锁保护结果数组
        let resultsLock = NSLock()
        let group = DispatchGroup()
        for provider in providers {
            group.enter()
            provider.fetchNotifiableTasks { tasks in
                resultsLock.lock()
                results.append(contentsOf: tasks)
                resultsLock.unlock()
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            resultsLock.lock()
            let tasks = results
            resultsLock.unlock()
            completion(tasks)
        }
    }
    
    // MARK: - LocalNotifiableTaskChangeDelegate
    func localNotifiableTaskDidChange() {
        onTaskChanged?()
    }
}

