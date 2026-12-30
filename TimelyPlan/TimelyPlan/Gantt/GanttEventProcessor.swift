//
//  GanttEventProcessor.swift
//  TimelyPlan
//
//  Created by caojun on 2026/8/29.
//

import Foundation
import UIKit

class GanttEventProcessor {
    
    /// 点击事项
    func clickEvent(_ event: GanttEvent) {
        switch event.source {
        case .todo:
            clickTodoEvent(event)
        case .goal:
            clickGoalEvent(event)
        }
    }
    
    /// 点击待办
    private func clickTodoEvent(_ event: GanttEvent) {
        guard let task = event.sourceItem as? TodoTask else {
            return
        }
        
        TodoPresenter.editTask(task)
    }
    
    /// 点击目标
    private func clickGoalEvent(_ event: GanttEvent) {
        guard let task = event.sourceItem as? GoalTask else {
            return
        }
        
        GoalPresenter.showActionViewController(for: task)
    }
}
