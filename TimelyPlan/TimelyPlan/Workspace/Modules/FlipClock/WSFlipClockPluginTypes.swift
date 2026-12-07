import Foundation

extension WSPluginType {

    /// 翻页时钟模块的组件类型。
    enum FlipClock {

        /// 翻页时钟·小·日期：以翻页卡片展示当天日期。
        static let smallDate = make("flipClockSmallDate", .small)

        /// 翻页时钟·中·时间：左右各一张翻页卡片分别展示时与分。
        static let mediumTime = make("flipClockMediumTime", .medium)

        /// 模块内全部类型，顺序即组件选择器的展示顺序
        static let all: [WSPluginType] = [
            smallDate,
            mediumTime,
        ]

        /// 模块内全部组件配置
        static let catalog: [WSPluginConfiguration] = [
            .init(WSFlipClockSmallDatePluginProvider(), title: "Date", subtitle: "Shows today's date with flip cards"),
            .init(WSFlipClockMediumTimePluginProvider(), title: "Time", subtitle: "Shows the current time with flip cards"),
        ]

        private static func make(_ rawValue: String, _ size: WSPluginSize) -> WSPluginType {
            return WSPluginType(rawValue, module: .flipClock, size: size)
        }
    }
}
