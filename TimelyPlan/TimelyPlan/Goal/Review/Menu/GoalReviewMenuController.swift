//
//  GoalReviewMenuController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/23.
//

import Foundation

/// 目标复盘操作菜单
enum GoalReviewMenuType: String, TPMenuRepresentable {
    case edit     /// 编辑
    case delete   /// 删除

    var title: String {
        switch self {
        case .edit:
            return resGetString("Edit")
        case .delete:
            return resGetString("Delete")
        }
    }

    var iconName: String? {
        switch self {
        case .edit:
            return "edit_24"
        case .delete:
            return "shred_24"
        }
    }

    var actionStyle: TPMenuActionStyle {
        if self == .delete {
            return .destructive
        }

        return .normal
    }
}

/// 目标复盘操作菜单控制器
class GoalReviewMenuController: TPBaseMenuController<GoalReviewMenuType> {

    /// 菜单作用的目标复盘
    let goalReview: GoalReview

    init(goalReview: GoalReview) {
        self.goalReview = goalReview
        super.init()
    }

    override func orderedMenuActionTypeLists() -> [Array<GoalReviewMenuType>] {
        return [[.edit], [.delete]]
    }

    override func menuActionTypes() -> [GoalReviewMenuType] {
        return [.edit, .delete]
    }
}
