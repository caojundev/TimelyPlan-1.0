//
//  GoalTaskMenuController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/9/5.
//

import Foundation

enum GoalTaskMenuType: String, TPMenuRepresentable {
    case completeAll
    case addRecord
    case reset /// 重置进度：删除全部记录
    
    case addToMyDay /// 添加到我的一天
    case removeFromMyDay /// 从我的一天移除
    
    case startFocus /// 开始专注
    
    case statistics  /// 统计
    case focusStats  /// 查看专注统计
    case move
    case edit       /// 编辑
    case delete     /// 删除
    
    var title: String {
        switch self {
        case .completeAll:
            return resGetString("Complete All")
        case .addRecord:
            return resGetString("Add Record")
        case .reset:
            return resGetString("Reset Progress")
        case .addToMyDay:
            return resGetString("Add to My Day")
        case .removeFromMyDay:
            return resGetString("Remove from My Day")
        case .startFocus:
            return resGetString("Start Focus")
        case .focusStats:
            return resGetString("Focus Statistics")
            
        case .statistics:
            return resGetString("Statistics")
        default:
            return resGetString(rawValue.capitalized)
        }
    }

    var iconName: String? {
        switch self {
        case .completeAll:
            return "habit_menu_completeAll_24"
        case .reset:
            return "habit_menu_reset_24"
        case .addRecord:
            return "plus_24"
        case .addToMyDay:
            return "myDay_add_24"
        case .removeFromMyDay:
            return "myDay_remove_24"
        case .startFocus:
            return "focus_24"
        case .statistics:
            return "chart_bar_24"
        case .focusStats:
            return "chart_pie_24"
        case .move:
            return "goal_task_action_move_24"
        case .delete:
            return "shred_24"
        default:
            return rawValue + "_24"
        }
    }
    
    var actionStyle: TPMenuActionStyle {
        if self == .delete {
            return .destructive
        }
        
        return .normal
    }
}

class GoalTaskMenuController: TPBaseMenuController<GoalTaskMenuType> {
    
    let task: GoalTask

    init(task: GoalTask) {
        self.task = task
        super.init()
    }
    
    override func orderedMenuActionTypeLists() -> [Array<GoalTaskMenuType>] {
        var lists: [Array<GoalTaskMenuType>]
        lists = [[.completeAll, .addRecord],
                 [.reset],
                 [.addToMyDay, .removeFromMyDay],
                 [.startFocus, .focusStats],
                 [.statistics],
                 [.move],
                 [.edit],
                 [.delete]]
        return lists
    }
    
    override func menuActionTypes() -> [GoalTaskMenuType] {
        var types: [GoalTaskMenuType] = [.reset,
                                         .startFocus,
                                         .statistics,
                                         .focusStats,
                                         .move,
                                         .edit,
                                         .delete]
        
        if !task.isCompleted {
            types.append(.completeAll)
            types.append(.addRecord)
        }
        
        if task.isAddedToMyDay {
            types.append(.removeFromMyDay)
        } else {
            types.append(.addToMyDay)
        }
        
        return types
    }

}

