//
//  TodoPresenter.swift
//  TimelyPlan
//
//  Created by caojun on 2024/11/27.
//

import Foundation
import UIKit

class TodoPresenter {
    
    /// 编辑任务
    static func editTask(_ task: TodoTask) {
        editTask(task, detailStyle: TodoSetting.shared.detailStyle)
    }
    
    /// 以指定样式编辑任务
    static func editTask(_ task: TodoTask, detailStyle: TodoTaskDetailStyle) {
        let editVC = TodoTaskEditViewController(task: task, detailStyle: detailStyle)
        let navController = UINavigationController(rootViewController: editVC)
        switch detailStyle {
        case .page:
            guard let topVC = UIViewController.topPresented else {
                return
            }
            
            topVC.slidePresent(navController,
                               configure: .rightSlideConfigure,
                               isInteractive: true,
                               animated: true,
                               completion: nil)
        case .sheet:
            if let sheet = navController.sheetPresentationController {
                sheet.prefersGrabberVisible = true
                sheet.detents = [.medium(), .large()]
                sheet.prefersScrollingExpandsWhenScrolledToEdge = true
            }
            
            navController.show()
        }
    }
    
    /// 显示板块管理
    static func showSectionManage(for list: TodoList?) {
        let vc = TodoSectionManageViewController(list: list)
        let navController = UINavigationController(rootViewController: vc)
        if let sheet = navController.sheetPresentationController {
            sheet.prefersGrabberVisible = true // 显示顶部的小横条抓手
            sheet.detents = [.medium(), .large()] // medium是半屏，large是全屏幕
            sheet.prefersScrollingExpandsWhenScrolledToEdge = true // 滚动到底部/顶部时自动展开/收起
        }
        
        navController.show()
    }
    
    /// 显示统计
    static func showStats(date: Date = .now) {
        let vc = TodoStatsMainViewController(type: .month, date: date)
        vc.showAsNavigationRoot()
    }
    
    /// 显示搜索
    static func showSearch() {
        let vc = TodoSearchMainViewController()
        vc.showAsNavigationRoot()
    }
    
    /// 显示设置
    static func showSettings() {
        let vc = TodoSettingViewController()
        vc.showAsNavigationRoot()
    }
    
    /// 标签编辑视图控制器
    static func showTagEditViewController(with tag: TodoEditingTag?, completion: ((TodoEditingTag) -> Bool)?){
        let vc = TodoTagEditViewController(tag: tag)
        vc.completion = completion
        vc.popoverShow()
    }
    
    /// 显示导入任务
    static func showTaskImporter(completion: @escaping([TodoImportTask]) -> Void) {
        let vc = TodoTaskImporterViewController()
        vc.completion = completion
        vc.showAsNavigationRoot()
    }
    
    /// 显示导入步骤
    static func showStepImporter(completion: @escaping([TodoStep]) -> Void) {
        let vc = TodoStepImporterViewController()
        vc.completion = completion
        vc.showAsNavigationRoot()
    }
    
    static func showMaxTagsLimitMessage() {
        let format = resGetString("You can select up to %ld tags.")
        let message = String(format: format, TodoConstant.taskMaxTagsCount)
        TPFeedbackQueue.common.postFeedback(text: message, position: .middle)
    }
}
