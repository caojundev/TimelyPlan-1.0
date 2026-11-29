//
//  WSFocusSmallTodayActivityContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/25.
//

import Foundation
import UIKit

// MARK: - 内容视图

/// 专注·小·今日活动的内容视图。
///
/// 自上而下依次展示头部（图标、标题与日期）、专注时长与次数、每小时活动视图。
class WSFocusSmallTodayActivityContentView: WSPluginContentView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 12.0)
        
        /// 活动视图的最大高度，含底部的时间刻度
        static let maximumActivityHeight: CGFloat = 56.0
        
        /// 头部高度
        static let headerHeight: CGFloat = 24.0
        
        /// 头部图标尺寸
        static let headerIconSize = CGSize(value: 20.0)
        
        /// 图标与标题的间距
        static let headerIconSpacing: CGFloat = 4.0
        
        /// 头部标题字体
        static let headerFont = UIFont.boldSystemFont(ofSize: 13.0)
        
        /// 日期字体
        static let dateFont = UIFont.boldSystemFont(ofSize: 11.0)
        
        /// 时长字体
        static let titleFont = UIFont.boldSystemFont(ofSize: 24.0)
        
        /// 时长单位字体
        static let titleUnitFont = UIFont.boldSystemFont(ofSize: 14.0)
        
        /// 次数字体
        static let subtitleFont = UIFont.boldSystemFont(ofSize: 13.0)
        
        /// 专注主色
        static let accentColor = Color(0x4A4DFF)
    }
    
    /// 头部：图标 + 标题 + 日期
    private lazy var headerView: TPImageInfoTextValueView = {
        let view = TPImageInfoTextValueView()
        view.imageName = "focus_stats_group_timer_24"
        view.imageConfig.size = Metrics.headerIconSize
        view.imageConfig.margins = UIEdgeInsets(right: Metrics.headerIconSpacing)
        view.imageConfig.color = Metrics.accentColor
        view.titleConfig = .withFont(Metrics.headerFont, textColor: Metrics.accentColor)
        view.title = resGetString("Today's Focus")
        return view
    }()
    
    /// 时长与次数
    private let infoView = TPInfoView()
    
    /// 每小时活动视图
    private let activityView = WSFocusHourlyActivityView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.padding = Metrics.padding
        
        infoView.titleConfig = .withFont(Metrics.titleFont,
                                         textColor: .label,
                                         adjustsFontSizeToFitWidth: true,
                                         minimumScaleFactor: 0.5)
        infoView.subtitleConfig = .withFont(Metrics.subtitleFont, textColor: .secondaryLabel)
        infoView.subtitleTopMargin = 5.0
        
        addSubview(headerView)
        addSubview(infoView)
        addSubview(activityView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 布局
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let contentFrame = layoutFrame()
        guard contentFrame.width > 0.0 && contentFrame.height > 0.0 else {
            return
        }
        
        layoutActivityView(in: contentFrame)
        
        headerView.size = CGSize(width: contentFrame.width, height: Metrics.headerHeight)
        headerView.origin = contentFrame.origin
        
        /// 时长与次数在头部与活动视图之间居中
        infoView.top = headerView.bottom
        infoView.left = contentFrame.minX
        infoView.width = contentFrame.width
        infoView.height = max(activityView.top - headerView.bottom, 0.0)
    }
    
    private func layoutActivityView(in contentFrame: CGRect) {
        /// 柱线总宽度固定，先按柱线宽度测量再居中；底部内边距由活动视图自己留给时间刻度
        let barsWidth = (activityView.lineWidth + activityView.lineMargin) * CGFloat(HOURS_PER_DAY)
            + activityView.lineMargin
        let horizontalInset = max((contentFrame.width - barsWidth) / 2.0, 0.0)
        activityView.padding.left = horizontalInset
        activityView.padding.right = horizontalInset
        
        activityView.size = CGSize(width: contentFrame.width,
                                   height: min(Metrics.maximumActivityHeight, contentFrame.height * 0.45))
        activityView.left = contentFrame.minX
        activityView.bottom = contentFrame.maxY
    }
    
    // MARK: - 渲染
    override func update(with dataItem: WSPluginDataItem?) {
        super.update(with: dataItem)
        
        guard let dataItem = dataItem as? WSFocusTodayActivityDataItem else {
            headerView.valueConfig = nil
            infoView.title = nil
            infoView.subtitle = nil
            activityView.hourlyActivity = nil
            setNeedsLayout()
            return
        }
        
        let dateString = dataItem.date.yearMonthDayWeekdaySymbolString(style: .short,
                                                                       omitYear: true,
                                                                       showRelativeDate: false,
                                                                       slashFormatted: true)
        headerView.valueConfig = .valueText(dateString,
                                            font: Metrics.dateFont,
                                            textColor: .secondaryLabel)
        infoView.title = dataItem.duration.attributedTitle(symbolFont: Metrics.titleUnitFont)
        
        if dataItem.times > 0 {
            let timesUnit = resGetString(dataItem.times == 1 ? "Time(count)" : "Times(count)")
            infoView.subtitle = "\(dataItem.times) \(timesUnit)"
        } else {
            infoView.subtitle = "--"
        }
        
        activityView.hourlyActivity = dataItem.hourlyActivity
        
        setNeedsLayout()
    }
}
