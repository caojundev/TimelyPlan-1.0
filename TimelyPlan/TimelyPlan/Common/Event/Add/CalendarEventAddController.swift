//
//  CalendarEventAddController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/8.
//

import Foundation

class CalendarEventAddController {
    
    weak var quickAddManager: TodoTaskQuickAddManager?
 
    func performAddMenuAction(with type: EventAddType, on date: Date) {
        let dateInfo = TaskDateInfo(date: date)
        if type == .todo {
            showQuickAddTask(with: dateInfo)
        } else if type == .calendar {
            createCalendarEvent(with: dateInfo)
        }
    }
    
    private func createCalendarEvent(with dateInfo: TaskDateInfo) {
        CalendarSystemManager.shared.createNewEvent(with: dateInfo)
    }
    
    func showQuickAddTask(on date: Date) {
        let dateInfo = TaskDateInfo(date: date)
        showQuickAddTask(with: dateInfo)
    }
    
    func showQuickAddTask(with dateRange: DateInterval) {
        guard let quickAddManager = quickAddManager else {
            return
        }

        quickAddManager.clearDraftTask()
        let task = quickAddTask(with: dateRange)
        quickAddManager.show(with: task)
    }
    
    private func showQuickAddTask(with dateInfo: TaskDateInfo) {
        guard let quickAddManager = quickAddManager else {
            return
        }

        // 检查并清理过期的草稿任务
        if shouldClearDraftTask(with: dateInfo) {
            quickAddManager.clearDraftTask()
        }
        
        let task = TodoQuickAddTask()
        task.schedule = TaskSchedule(dateInfo: dateInfo, reminder: nil, repeatRule: nil)
        task.isAddedToMyDay = true
        quickAddManager.show(with: task)
    }
    
    private func shouldClearDraftTask(with dateInfo: TaskDateInfo) -> Bool {
        guard let draftTask = quickAddManager?.draftTask,
              let draftDateInfo = draftTask.schedule?.dateInfo else {
            return quickAddManager?.draftTask != nil // 无日期信息的草稿需要清理
        }
        
        return draftDateInfo != dateInfo
    }
    
    private func quickAddTask(with dateRange: DateInterval) -> TodoQuickAddTask {
        let dateInfo = TaskDateInfo(startDate: dateRange.start,
                                    endDate: dateRange.end,
                                    isAllDay: false)
        let reminder = CalendarSetting.shared.timedEventReminder
        let schedule = TaskSchedule(dateInfo: dateInfo,
                                    reminder: reminder,
                                    repeatRule: nil)
        let task = TodoQuickAddTask()
        task.schedule = schedule
        return task
    }
    
    private func quickAddTask(on date: Date) -> TodoQuickAddTask {
        let dateInfo = TaskDateInfo(date: date)
        let reminder = CalendarSetting.shared.allDayEventReminder
        let schedule = TaskSchedule(dateInfo: dateInfo,
                                    reminder: reminder,
                                    repeatRule: nil)
        let task = TodoQuickAddTask()
        task.schedule = schedule
        return task
    }
}
