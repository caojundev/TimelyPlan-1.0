//
//  WSCalendarMediumTwoMonthsPluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/11/8.
//

import Foundation
import UIKit

// MARK: - 组件提供者

/// 日历·中·双月历的组件提供者。
class WSCalendarMediumTwoMonthsPluginProvider: WSPluginProvider {

    var type: WSPluginType {
        return .CalendarMonth.mediumTwoMonths
    }

    func makeContentView() -> WSPluginContentView {
        return WSCalendarMediumTwoMonthsContentView()
    }

    func makeContentInteractor(plugin: WSPlugin, context: WSPluginContext) -> WSPluginContentInteractor {
        return WSCalendarMediumTwoMonthsContentInteractor(plugin: plugin, context: context)
    }
}

// MARK: - 内容交互器

/// 日历·中·双月历的内容交互器：同时取本月与下月的数据。
class WSCalendarMediumTwoMonthsContentInteractor: WSCalendarMonthContentInteractor {

    override var monthCount: Int {
        return 2
    }
}
