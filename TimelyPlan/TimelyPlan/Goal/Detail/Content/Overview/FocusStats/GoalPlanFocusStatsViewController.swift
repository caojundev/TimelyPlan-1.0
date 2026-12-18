//
//  GoalPlanFocusStatsViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/16.
//

import Foundation
import UIKit

/// 目标计划专注统计视图控制器
///
/// 展示目标计划下所有任务的专注统计数据，底部固定显示目标计划信息。
class GoalPlanFocusStatsViewController: FocusStatsBaseViewController,
                                        FocusSessionProcessorDelegate {

    /// 信息视图间距
    let infoViewEdgeMargins = UIEdgeInsets(value: 10.0)

    /// 信息视图高度
    let infoViewHeight = 80.0

    /// 目标计划
    let goalPlan: GoalPlan

    /// 信息视图
    var infoView: GoalPlanFocusStatsInfoView!

    init(goalPlan: GoalPlan, tasks: [TaskRepresentable]) {
        self.goalPlan = goalPlan
        super.init(tasks: tasks, type: .week, allowTypes: StatsType.allCases, date: .now)
        self.setupInfoView(goalPlan: goalPlan, tasks: tasks)
        FocusRepository.addUpdater(self, for: [.session])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setupInfoView(goalPlan: GoalPlan, tasks: [TaskRepresentable]) {
        let infoView = GoalPlanFocusStatsInfoView(goalPlan: goalPlan, tasks: tasks)
        self.infoView = infoView
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        self.contentInset = UIEdgeInsets(bottom: infoViewHeight + infoViewEdgeMargins.verticalLength)
        self.layoutInfoView(infoView)
    }

    override func handleFirstAppearance() {
        self.view.addSubview(self.infoView)
        self.layoutInfoView(infoView, isHidden: true) /// 隐藏infoView
        UIView.animate(withDuration: 0.6,
                       delay: 0.0,
                       usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.5,
                       options: .curveEaseInOut,
                       animations: {
            self.layoutInfoView(self.infoView)
        }, completion: nil)
    }

    /// 布局目标计划信息视图
    private func layoutInfoView(_ infoView: UIView, isHidden: Bool = false) {
        let layoutFrame = view.safeLayoutFrame().inset(by: infoViewEdgeMargins)
        let cornerRadius = 16.0
        infoView.width = min(640.0, layoutFrame.width)
        infoView.height = infoViewHeight
        if isHidden {
            infoView.top = view.height
        } else {
            infoView.bottom = layoutFrame.maxY
        }

        infoView.centerX = layoutFrame.midX
        infoView.layer.cornerRadius = cornerRadius
        infoView.layer.setLayerShadow(color: Color(0x000000, 0.1),
                                      offset: CGSize(width: 0.0, height: -2.0),
                                      radius: cornerRadius)
        infoView.layoutIfNeeded()
    }

    // MARK: - FocusSessionProcessorDelegate
    func didChangeRemoteFocusSession(with results: EntityChangeResults<FocusSession>?) {
        infoView.reloadData()
    }

    func didAddFocusSessions(_ sessions: [FocusSession]) {
        infoView.reloadData()
    }

    func didUpdateFocusSession(_ session: FocusSession) {
        infoView.reloadData()
    }

    func didDeleteFocusSession(_ session: FocusSession) {
        infoView.reloadData()
    }
}

/// 目标计划信息视图
class GoalPlanFocusStatsInfoView: FocusStatsInfoView {

    /// 目标计划
    let goalPlan: GoalPlan

    /// 目标任务数组
    let tasks: [TaskRepresentable]

    /// 目标计划信息
    private lazy var planInfoView: GoalPlanListInfoView = {
        let view = GoalPlanListInfoView()
        view.titleConfig.font = UIFont.boldSystemFont(ofSize: 16.0)
        view.titleConfig.numberOfLines = 1
        return view
    }()

    init(goalPlan: GoalPlan, tasks: [TaskRepresentable], showDuration: Bool = true) {
        self.goalPlan = goalPlan
        self.tasks = tasks
        super.init(showDuration: showDuration)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        super.setupSubviews()
        self.padding = UIEdgeInsets(top: 10.0, left: 16.0, bottom: 10.0, right: 10.0)
        planInfoView.color = goalPlan.color ?? GoalConfig.goalPlanDefaultColor
        planInfoView.title = goalPlan.displayName
        planInfoView.subtitle = GoalPlanDetailProvider.detail(for: goalPlan)
        self.addSubview(planInfoView)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let layoutFrame = self.layoutFrame()
        planInfoView.width = layoutFrame.width - (durationInfoView?.width ?? 0.0)
        planInfoView.height = layoutFrame.height
        planInfoView.left = layoutFrame.minX
        planInfoView.top = layoutFrame.minY
    }

    override func reloadData() {
        guard let durationInfoView = self.durationInfoView else {
            return
        }

        FocusRepository.fetchDuration(forTasks: self.tasks) { result in
            durationInfoView.title = Duration(result).attributedTitle()
        }
    }
}
