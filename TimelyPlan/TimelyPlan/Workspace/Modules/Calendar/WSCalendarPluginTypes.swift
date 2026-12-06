import Foundation

// 日历组件较多，按日期、月历、日程、事项条拆成四个模块，各自对应一个 `WSPluginModule`。

extension WSPluginType {

    /// 日历日期模块的组件类型。
    enum CalendarDate {

        /// 日历·小·经典日期：红色月份抬头，日期与星期居中。
        static let smallClassicDate = make("calendarSmallClassicDate", .small)

        /// 日历·小·极简日期：月份与星期靠上左对齐，日期左对齐放大。
        static let smallMinimalDate = make("calendarSmallMinimalDate", .small)

        /// 日历·小·今日事项数目：与极简日期一致，左下角展示今日日程数目。
        static let smallCount = make("calendarSmallCount", .small)

        /// 模块内全部类型，顺序即组件选择器的展示顺序
        static let all: [WSPluginType] = [
            smallClassicDate, smallMinimalDate, smallCount,
        ]

        /// 模块内全部组件配置
        static let catalog: [WSPluginConfiguration] = [
            .init(WSCalendarSmallClassicDatePluginProvider(), title: "Classic Date", subtitle: "Shows today's date with a red month banner"),
            .init(WSCalendarSmallMinimalDatePluginProvider(), title: "Minimal Date", subtitle: "Shows today's date in a minimal layout"),
            .init(WSCalendarSmallCountPluginProvider(), title: "Today Count", subtitle: "Shows today's date with the number of events"),
        ]

        private static func make(_ rawValue: String, _ size: WSPluginSize) -> WSPluginType {
            return WSPluginType(rawValue, module: .calendarDate, size: size)
        }
    }

    /// 日历月历模块的组件类型。
    enum CalendarMonth {

        /// 日历·小·单月历：整月网格，日期下方用小圆点展示当天事项。
        static let smallSingleMonth = make("calendarSmallSingleMonth", .small)

        /// 日历·中·双月历：本月与下月左右排列，每月占据一半宽度。
        static let mediumTwoMonths = make("calendarMediumTwoMonths", .medium)

        /// 日历·中·月历与事项列表：左侧本月月历，右侧本月的事项列表。
        static let mediumMonthEventList = make("calendarMediumMonthEventList", .medium)

        /// 模块内全部类型，顺序即组件选择器的展示顺序
        static let all: [WSPluginType] = [
            smallSingleMonth, mediumTwoMonths, mediumMonthEventList,
        ]

        /// 模块内全部组件配置
        static let catalog: [WSPluginConfiguration] = [
            .init(WSCalendarSmallSingleMonthPluginProvider(), title: "Month Calendar", subtitle: "Shows this month's calendar with event dots"),
            .init(WSCalendarMediumTwoMonthsPluginProvider(), title: "Two Months", subtitle: "Shows this month and next month side by side"),
            .init(WSCalendarMediumMonthEventListPluginProvider(), title: "Month & Events", subtitle: "Shows this month's calendar with its events"),
        ]

        private static func make(_ rawValue: String, _ size: WSPluginSize) -> WSPluginType {
            return WSPluginType(rawValue, module: .calendarMonth, size: size)
        }
    }

    /// 日历时间线的组件类型。
    enum CalendarTimeline {

        /// 日历·中·时间线：当前整点起 4 个小时的刻度与事项。
        static let mediumTimeline = make("calendarMediumTimeline", .medium)

        /// 日历·大·时间线：当前整点起 6 个小时的刻度与事项。
        static let largeTimeline = make("calendarLargeTimeline", .large)

        /// 日历·大·两天时间线：左侧今天，右侧明天的固定时间段。
        static let largeTimelineTwoDays = make("calendarLargeTimelineTwoDays", .large)

        /// 时间线的全部类型，顺序即组件选择器的展示顺序
        static let all: [WSPluginType] = [
            mediumTimeline, largeTimeline, largeTimelineTwoDays,
        ]

        /// 时间线的全部组件配置
        static let catalog: [WSPluginConfiguration] = [
            .init(WSCalendarMediumTimelineTodayPluginProvider(), title: "Timeline", subtitle: "Shows upcoming events"),
            .init(WSCalendarLargeTimelineTodayPluginProvider(), title: "Timeline", subtitle: "Shows upcoming events"),
            .init(WSCalendarLargeTimelineTwoDaysPluginProvider(), title: "2-Day Timeline", subtitle: "Shows upcoming events for today and tomorrow"),
        ]

        private static func make(_ rawValue: String, _ size: WSPluginSize) -> WSPluginType {
            return WSPluginType(rawValue, module: .calendarTimeline, size: size)
        }
    }

    /// 日历日程列表的组件类型。
    enum CalendarEventList {

        /// 日历·小·最近事项：按天分组列出最近的事项，只展示时间。
        static let smallUpcoming = make("calendarSmallUpcoming", .small)

        /// 日历·中·最近事项：按天分组列出最近的事项，展示时间与来源。
        static let mediumUpcoming = make("calendarMediumUpcoming", .medium)

        /// 日历·大·最近事项：按天分组列出最近的事项，展示时间与来源。
        static let largeUpcoming = make("calendarLargeUpcoming", .large)

        /// 日历·中·今明两天：按今天、明天两列展示事项。
        static let mediumTwoDays = make("calendarMediumTwoDays", .medium)

        /// 日历·大·今明两天：按今天、明天两列展示事项。
        static let largeTwoDays = make("calendarLargeTwoDays", .large)

        /// 日程列表的全部类型，顺序即组件选择器的展示顺序
        static let all: [WSPluginType] = [
            smallUpcoming, mediumUpcoming, largeUpcoming,
            mediumTwoDays, largeTwoDays,
        ]

        /// 日程列表的全部组件配置
        static let catalog: [WSPluginConfiguration] = [
            .init(WSCalendarSmallUpcomingPluginProvider(), title: "Upcoming Events", subtitle: "Lists upcoming events grouped by day"),
            .init(WSCalendarMediumUpcomingPluginProvider(), title: "Upcoming Events", subtitle: "Lists upcoming events grouped by day with their source"),
            .init(WSCalendarLargeUpcomingPluginProvider(), title: "Upcoming Events", subtitle: "Lists upcoming events grouped by day with their source"),
            .init(WSCalendarMediumTwoDaysPluginProvider(), title: "Today & Tomorrow", subtitle: "Shows events for today and tomorrow"),
            .init(WSCalendarLargeTwoDaysPluginProvider(), title: "Today & Tomorrow", subtitle: "Shows events for today and tomorrow"),
        ]

        private static func make(_ rawValue: String, _ size: WSPluginSize) -> WSPluginType {
            return WSPluginType(rawValue, module: .calendarEventList, size: size)
        }
    }

    /// 日历事项条模块的组件类型。
    enum CalendarEventBar {

        /// 日历·中·事项条（2 天）：展示今天起 2 天的事项条。
        static let mediumEventBar2Days = make("calendarMediumEventBar2Days", .medium)

        /// 日历·中·事项条（3 天）：展示今天起 3 天的事项条。
        static let mediumEventBar3Days = make("calendarMediumEventBar3Days", .medium)

        /// 日历·中·事项条（4 天）：展示今天起 4 天的事项条。
        static let mediumEventBar4Days = make("calendarMediumEventBar4Days", .medium)

        /// 日历·中·事项条（5 天）：展示今天起 5 天的事项条。
        static let mediumEventBar5Days = make("calendarMediumEventBar5Days", .medium)

        /// 日历·中·事项条（6 天）：展示今天起 6 天的事项条。
        static let mediumEventBar6Days = make("calendarMediumEventBar6Days", .medium)

        /// 日历·中·周事项条（本周）：展示本周的事项条。
        static let mediumWeekEventBar = make("calendarMediumWeekEventBar", .medium)

        /// 日历·大·周事项条（2 周）：展示本周起 2 周的事项条。
        static let largeWeekEventBar2Weeks = make("calendarLargeWeekEventBar2Weeks", .large)

        /// 日历·大·周事项条（3 周）：展示本周起 3 周的事项条。
        static let largeWeekEventBar3Weeks = make("calendarLargeWeekEventBar3Weeks", .large)

        /// 日历·大·周事项条（4 周）：展示本周起 4 周的事项条。
        static let largeWeekEventBar4Weeks = make("calendarLargeWeekEventBar4Weeks", .large)

        /// 日历·大·月事项条（当月）：按当月网格展示 5~6 周的事项条。
        static let largeMonthEventBar = make("calendarLargeMonthEventBar", .large)

        /// 模块内全部类型，顺序即组件选择器的展示顺序
        static let all: [WSPluginType] = [
            mediumEventBar2Days, mediumEventBar3Days, mediumEventBar4Days, mediumEventBar5Days,
            mediumEventBar6Days,
            mediumWeekEventBar, largeWeekEventBar2Weeks, largeWeekEventBar3Weeks, largeWeekEventBar4Weeks,
            largeMonthEventBar,
        ]

        /// 模块内全部组件配置
        static let catalog: [WSPluginConfiguration] = [
            .init(WSCalendarMediumDayEventBar2DaysPluginProvider(), title: "Next 2 Days", subtitle: "Shows the next 2 days of events as bars"),
            .init(WSCalendarMediumDayEventBar3DaysPluginProvider(), title: "Next 3 Days", subtitle: "Shows the next 3 days of events as bars"),
            .init(WSCalendarMediumDayEventBar4DaysPluginProvider(), title: "Next 4 Days", subtitle: "Shows the next 4 days of events as bars"),
            .init(WSCalendarMediumDayEventBar5DaysPluginProvider(), title: "Next 5 Days", subtitle: "Shows the next 5 days of events as bars"),
            .init(WSCalendarMediumDayEventBar6DaysPluginProvider(), title: "Next 6 Days", subtitle: "Shows the next 6 days of events as bars"),
            .init(WSCalendarMediumWeekEventBarPluginProvider(), title: "This Week", subtitle: "Shows this week's events as bars"),
            .init(WSCalendarLargeWeekEventBar2WeeksPluginProvider(), title: "Next 2 Weeks", subtitle: "Shows the next 2 weeks of events as bars"),
            .init(WSCalendarLargeWeekEventBar3WeeksPluginProvider(), title: "Next 3 Weeks", subtitle: "Shows the next 3 weeks of events as bars"),
            .init(WSCalendarLargeWeekEventBar4WeeksPluginProvider(), title: "Next 4 Weeks", subtitle: "Shows the next 4 weeks of events as bars"),
            .init(WSCalendarLargeMonthEventBarPluginProvider(), title: "This Month", subtitle: "Shows this month's events as bars"),
        ]

        private static func make(_ rawValue: String, _ size: WSPluginSize) -> WSPluginType {
            return WSPluginType(rawValue, module: .calendarEventBar, size: size)
        }
    }
}
