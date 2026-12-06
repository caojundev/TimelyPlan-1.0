//
//  WSCalendarSmallSingleMonthPluginProvider.swift
//  TimelyPlan
//
//  Created by caojun on 2026/11/8.
//

import Foundation
import UIKit

/// 日历·小·单月历的组件提供者。
class WSCalendarSmallSingleMonthPluginProvider: WSPluginProvider {

    var type: WSPluginType {
        return .CalendarMonth.smallSingleMonth
    }

    func makeContentView() -> WSPluginContentView {
        return WSCalendarSmallSingleMonthContentView()
    }

    func makeContentInteractor(plugin: WSPlugin, context: WSPluginContext) -> WSPluginContentInteractor {
        return WSCalendarMonthContentInteractor(plugin: plugin, context: context)
    }
}
