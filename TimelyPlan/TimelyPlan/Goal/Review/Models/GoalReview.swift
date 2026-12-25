//
//  GoalReview.swift
//  TimelyPlan
//
//  Created by caojun on 2026/12/18.
//

import Foundation

struct GoalReviewKey {
    static let goalPlan = "goalPlan"
    static let goalPlanIdentifier = "goalPlan.identifier"
    static let identifier = "identifier"
    static let creationDate = "creationDate"
    static let reviewDate = "reviewDate"
    static let reviewDay = "reviewDay"
    static let focusDuration = "focusDuration"
    static let diagnosis = "diagnosis"
    static let state = "state"
    static let summary = "summary"
    static let snapshotsJSON = "snapshotsJSON"
}

/// 目标复盘
class GoalReview: NSObject {

    /// 诊断
    enum Diagnosis: Int, Codable, TPMenuRepresentable {
        case smooth  // 顺利
        case average // 一般
        case blocked // 受阻

        static func titles() -> [String] {
            return ["Smooth",
                    "Average",
                    "Blocked"]
        }
        
        var iconName: String? {
            switch self {
            case .smooth:
                return "goal_review_diagnosis_smooth_24"
            case .average:
                return "goal_review_diagnosis_average_24"
            case .blocked:
                return "goal_review_diagnosis_blocked_24"
            }
        }
        
        /// 卡片诊断标签主色
        var color: UIColor {
            switch self {
            case .smooth:
                return Color(light: 0x16A34A, dark: 0x4ADE80)
            case .average:
                return Color(light: 0xD97706, dark: 0xFBBF24)
            case .blocked:
                return Color(light: 0xDC2626, dark: 0xF87171)
            }
        }
    }

    /// 快照
    struct Snapshot: Codable, Equatable, TPHexColorConvertible {
        var colorHex: String? // 十六进制颜色字符串
        let title: String     // 标题
        let amount: Int64     // 有符号完成量
    }

    /// 复盘唯一标识
    let identifier: String

    /// 创建日期
    var creationDate: Date?

    /// 复盘日期
    var reviewDate: Date?

    /// 专注时长（秒）
    var focusDuration: Duration

    /// 诊断
    var diagnosis: Diagnosis

    /// 状态（1～5）
    var state: Int

    /// 总结
    var summary: String?

    /// 所属目标计划
    var goalPlan: GoalPlanFeature?

    /// 快照 JSON 字符串
    private let snapshotsJSON: String?

    /// 快照数组（懒加载，从 JSON 反序列化）
    private(set) lazy var snapshots: [Snapshot]? = {
        guard let json = snapshotsJSON else {
            return nil
        }

        return [Snapshot].model(with: json)
    }()

    init(identifier: String = UUID().uuidString,
         creationDate: Date? = nil,
         reviewDate: Date? = nil,
         focusDuration: Duration = 0,
         diagnosis: Diagnosis = .average,
         state: Int = 3,
         summary: String? = nil,
         snapshotsJSON: String? = nil,
         goalPlan: GoalPlanFeature? = nil) {
        self.identifier = identifier
        self.creationDate = creationDate
        self.reviewDate = reviewDate
        self.focusDuration = focusDuration
        self.diagnosis = diagnosis
        self.state = state
        self.summary = summary
        self.snapshotsJSON = snapshotsJSON
        self.goalPlan = goalPlan
        super.init()
    }

    /// 根据 CoreData 目标复盘创建模型
    convenience init(content: CDGoalReview) {
        self.init(identifier: content.identifier ?? UUID().uuidString,
                  creationDate: content.creationDate,
                  reviewDate: content.reviewDate,
                  focusDuration: Int(content.focusDuration),
                  diagnosis: Diagnosis(rawValue: Int(content.diagnosis)) ?? .average,
                  state: Int(content.state),
                  summary: content.summary,
                  snapshotsJSON: content.snapshotsJSON,
                  goalPlan: content.goalPlan?.feature)
    }

    // MARK: - 等同性判断
    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(identifier)
        hasher.combine(state)
        return hasher.finalize()
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? GoalReview else { return false }
        if self === other { return true }
        return editingReview == other.editingReview
            && creationDate == other.creationDate
    }

    // MARK: - IGListDiffable
    override func diffIdentifier() -> NSObjectProtocol {
        return identifier as NSString
    }

    override func isEqual(toDiffableObject object: ListDiffable?) -> Bool {
        guard let other = object as? GoalReview else { return false }
        if self === other { return true }
        return identifier == other.identifier
            && editingReview == other.editingReview
    }
}

/// 目标复盘编辑模型
struct GoalEditingReview: Equatable {

    /// 创建日期
    var creationDate: Date?

    /// 复盘日期
    var reviewDate: Date?

    /// 诊断
    var diagnosis: GoalReview.Diagnosis = .average

    /// 专注时长（秒）
    var focusDuration: Duration = 0

    /// 状态（1～5）
    var state: Int = 3

    /// 总结
    var summary: String?

    /// 快照数组
    var snapshots: [GoalReview.Snapshot]?

    /// 所属目标计划
    var goalPlan: GoalPlanFeature?

    init(creationDate: Date? = nil,
         reviewDate: Date? = nil,
         diagnosis: GoalReview.Diagnosis = .average,
         focusDuration: Duration = 0,
         state: Int = 3,
         summary: String? = nil,
         snapshots: [GoalReview.Snapshot]? = nil,
         goalPlan: GoalPlanFeature? = nil) {
        self.creationDate = creationDate
        self.reviewDate = reviewDate
        self.diagnosis = diagnosis
        self.focusDuration = focusDuration
        self.state = state
        self.summary = summary
        self.snapshots = snapshots
        self.goalPlan = goalPlan
    }

    static func == (lhs: GoalEditingReview, rhs: GoalEditingReview) -> Bool {
        return lhs.creationDate == rhs.creationDate
            && lhs.reviewDate == rhs.reviewDate
            && lhs.diagnosis == rhs.diagnosis
            && lhs.focusDuration == rhs.focusDuration
            && lhs.state == rhs.state
            && lhs.summary == rhs.summary
            && lhs.snapshots == rhs.snapshots
            && lhs.goalPlan == rhs.goalPlan
    }
}

// MARK: - 编辑复盘
extension GoalReview {

    /// 编辑目标复盘
    var editingReview: GoalEditingReview {
        var review = GoalEditingReview()
        review.creationDate = creationDate
        review.reviewDate = reviewDate
        review.diagnosis = diagnosis
        review.focusDuration = focusDuration
        review.state = state
        review.summary = summary
        review.snapshots = snapshots
        review.goalPlan = goalPlan
        return review
    }

    /// 判断编辑内容是否与当前复盘相同
    func isSameReview(as editingReview: GoalEditingReview) -> Bool {
        let current = self.editingReview
        return current == editingReview
    }
}

/// 目标复盘改变
enum GoalReviewChange: Equatable {

    /// 内容（日期、诊断、状态、总结、快照、所属目标计划等整体更新）
    case content(oldValue: GoalEditingReview, newValue: GoalEditingReview)
}

/// 目标复盘日分组
class GoalReviewDayGroup: NSObject, GroupRepresentable {

    /// 复盘日键
    let day: DayIntegerKey

    /// 当日复盘列表
    var reviews: [GoalReview]
    
    init(day: DayIntegerKey, reviews: [GoalReview] = []) {
        self.day = day
        self.reviews = reviews
        super.init()
    }
    
    // MARK: - GroupRepresentable
    var items: [ListDiffable]? {
        return reviews
    }
    
    // MARK: - 等同性判断
    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(day)
        return hasher.finalize()
    }
    
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? GoalReviewDayGroup else { return false }
        if self === other { return true }
        return day == other.day
    }
    
    // MARK: - ListDiffable
    override func diffIdentifier() -> NSObjectProtocol {
        return String(day) as NSString
    }
    
    override func isEqual(toDiffableObject object: ListDiffable?) -> Bool {
        return isEqual(object)
    }
}

extension Array where Element == GoalReview {

    /// 所有标识
    var identifiers: [String] {
        return self.map { $0.identifier }
    }
}
