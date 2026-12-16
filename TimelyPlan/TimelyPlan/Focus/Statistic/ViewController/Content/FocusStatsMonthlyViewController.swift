//
//  FocusStatsMonthlyViewController.swift
//  TimelyPlan
//
//  Created by caojun on 2024/4/9.
//

import Foundation
import UIKit

class FocusStatsMonthlyViewController: FocusStatsContentViewController {
    
    init(date: Date = .now) {
        super.init(type: .month, date: date, firstWeekday: FocusSetting.shared.firstWeekday)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func fetchSectionControllers(completion: @escaping([TPCollectionBaseSectionController]) -> Void) {
        FocusRepository.fetchMonthlyStats(forTasks: tasks,
                                timer: timer,
                                inMonthContaining: date,
                                includeArchivedTimer: showArchivedTimer) { dataItem in
            let sectionControllers = self.sectionControllers(with: dataItem)
            completion(sectionControllers)
        }
    }
    
    func sectionControllers(with dataItem: FocusStatsDataItem) -> [TPCollectionItemSectionController] {
        var sectionControllers = [TPCollectionItemSectionController]()
        let summarySectionController = dataItem.summarySectionController(type: type)
        sectionControllers.append(summarySectionController)
        
        /// 月日历
        let calendarMonthSectionController = calendarMonthSectionController(with: dataItem)
        sectionControllers.append(calendarMonthSectionController)
        
        /// 详情
        let detailSectionController = detailSectionController(with: dataItem)
        sectionControllers.append(detailSectionController)
        
        let durationSectionController = durationSectionController(with: dataItem)
        let scoreTrendsSectionController = scoreTrendsSectionController(with: dataItem)
        let mostFocusedTimeSectionController = dataItem.mostFocusedTimeSectionController
        let timelineSectionController = timelineSectionController(with: dataItem)
        let historyDaySectionController = dataItem.historyDaySectionController
        sectionControllers.append(contentsOf: [durationSectionController,
                                               scoreTrendsSectionController,
                                               mostFocusedTimeSectionController,
                                               timelineSectionController,
                                               historyDaySectionController])
        return sectionControllers
    }
    
    // MARK: - 月日历
    func calendarMonthSectionController(with dataItem: FocusStatsDataItem) -> TPCollectionItemSectionController {
        let sectionController = FocusStatsCalendarMonthSectionController(dataItem: dataItem,
                                                                         date: date,
                                                                         firstWeekday: firstWeekday)
        return sectionController
    }
    
    // MARK: - 专注时长
    func durationSectionController(with dataItem: FocusStatsDataItem) -> TPCollectionItemSectionController {
        let barMarks = dataItem.durationChartMarks(xValueForDate: { date in
            return CGFloat(date.day)
        })
    
        let chartItem = BarChartItem()
        chartItem.barMarks = barMarks
        chartItem.xAxis = .monthDaysAxis(date: date)
        chartItem.xAxis.guideline?.style = .solid
        if barMarks.count > 0 {
            chartItem.yAxis = .yAxisWithGuideline(chartMarks: barMarks) { value in
                return Duration(value).title
            }
        } else {
            chartItem.yAxis = .defaultDurationYAxis
        }
        
        let sectionController = StatsBarChartSectionController()
        sectionController.cellItem.headerTitle = resGetString("Monthly Focus")
        sectionController.chartItem = chartItem
        return sectionController
    }
    
    // MARK: - 平均得分趋势
    func scoreTrendsSectionController(with dataItem: FocusStatsDataItem) -> StatsBarChartSectionController {
        let dateRange = date.rangeOfThisMonth()
        let barMarks = dataItem.scoreChartMarks(in: dateRange) { date in
            return CGFloat(date.day)
        }
        
        let chartItem = BarChartItem()
        chartItem.barMarks = barMarks
        chartItem.xAxis = .monthDaysAxis(date: date)
        chartItem.yAxis = .scoreAxis()
        
        let sectionController = StatsBarChartSectionController()
        sectionController.cellItem.headerTitle = resGetString("Score Trends")
        sectionController.chartItem = chartItem
        return sectionController
    }
    
    /// 时间线
    func timelineSectionController(with dataItem: FocusStatsDataItem) -> RectangleChartSectionController {
        let xAxis = ChartAxis.monthDaysAxis(date: date, startFromZero: false)
        let rectangleMarks = dataItem.timelineChartMarks { date in
            let index = CGFloat(date.day)
            let xStart = index - xAxis.stepValue / 2.0
            let xEnd = xStart + xAxis.stepValue
            return (xStart, xEnd)
        }
    
        let chartItem = RectangleChartItem()
        chartItem.xAxis = xAxis
        chartItem.xAxis.guideline?.style = .solid
        
        chartItem.yAxis = .timelineYAxis()
        chartItem.rectangleMarks = rectangleMarks
        
        let sectionController = RectangleChartSectionController()
        sectionController.cellItem.headerTitle = resGetString("Focus Timeline")
        sectionController.chartItem = chartItem
        return sectionController
    }
    
}
