//
//  WSFocusSmallMonthHeatMapContentView.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/26.
//

import Foundation
import UIKit

// MARK: - 内容视图

/// 专注·小·本月热力图的内容视图。
///
/// 自上而下依次展示头部（图标、标题与日期）、专注时长、当月热力图。
class WSFocusSmallMonthHeatMapContentView: WSPluginContentView {
    
    /// 布局尺寸
    private enum Metrics {
        
        /// 内容与组件边缘的间距
        static let padding = UIEdgeInsets(value: 12.0)
        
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
        
        /// 信息区与热力图的间距
        static let heatMapSpacing: CGFloat = 4.0
        
        /// 时长字体
        static let titleFont = UIFont.boldSystemFont(ofSize: 20.0)
        
        /// 时长单位字体
        static let titleUnitFont = UIFont.boldSystemFont(ofSize: 10.0)
        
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
        view.title = resGetString("Month's Focus")
        return view
    }()
    
    /// 时长
    private let infoView = TPInfoView()
    
    /// 本月热力图
    private let heatMapView = WSFocusMonthHeatMapView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.padding = Metrics.padding
        
        infoView.titleConfig = .withFont(Metrics.titleFont,
                                         textColor: .label,
                                         adjustsFontSizeToFitWidth: true,
                                         minimumScaleFactor: 0.5)
        
        addSubview(headerView)
        addSubview(infoView)
        addSubview(heatMapView)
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
        
        headerView.size = CGSize(width: contentFrame.width, height: Metrics.headerHeight)
        headerView.origin = contentFrame.origin
        
        /// 时长按文案行高固定高度，剩余空间全部留给热力图
        let infoHeight = ceil(Metrics.titleFont.lineHeight)
        infoView.size = CGSize(width: contentFrame.width, height: infoHeight)
        infoView.left = contentFrame.minX
        infoView.top = headerView.bottom
        
        heatMapView.size = CGSize(width: contentFrame.width,
                                  height: max(contentFrame.maxY - infoView.bottom - Metrics.heatMapSpacing, 0.0))
        heatMapView.left = contentFrame.minX
        heatMapView.top = infoView.bottom + Metrics.heatMapSpacing
    }
    
    // MARK: - 渲染
    override func update(with dataItem: WSPluginDataItem?) {
        super.update(with: dataItem)
        
        guard let dataItem = dataItem as? WSFocusMonthHeatMapDataItem else {
            headerView.valueConfig = nil
            infoView.title = nil
            heatMapView.days = []
            heatMapView.dayLevels = [:]
            setNeedsLayout()
            return
        }
        
        headerView.valueConfig = .valueText(dataItem.date.yearMonthString,
                                            font: Metrics.dateFont,
                                            textColor: .secondaryLabel)
        infoView.title = dataItem.duration.attributedTitle(symbolFont: Metrics.titleUnitFont)
        
        heatMapView.days = dataItem.date.calendarMonthDays(firstWeekday: Weekday.firstWeekday)
        heatMapView.month = dataItem.date.month
        heatMapView.dayLevels = dataItem.dayLevels
        
        setNeedsLayout()
    }
}
