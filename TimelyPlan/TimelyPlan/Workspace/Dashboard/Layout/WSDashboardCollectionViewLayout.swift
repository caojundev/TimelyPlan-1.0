//
//  WSDashboardCollectionViewLayout.swift
//  TimelyPlan
//
//  Created by caojun on 2026/10/19.
//

import Foundation
import UIKit

// MARK: - 工作台布局
/// 工作台自定义网格布局。
///
/// 以最小的组件尺寸作为网格单元（1x1）排布：
/// - 小号：1 列 1 行
/// - 中号：2 列 1 行
/// - 大号：2 列 2 行
/// - 自适应：整行宽度，高度由组件按宽度计算
///
/// 排布规则：
/// 1. 大号组件只在紧跟在上一个大号之后（且同行还有空位）时才与之并排，否则另起一行，
///    避免「前面是小尺寸、后面接大尺寸」时小尺寸下方出现空隙；
/// 2. 小号与中号组件自当前行向下寻找空位，因此大号右侧的空隙可以用中号或小号纵向填满；
/// 3. 自适应组件独占一行，并结束当前网格块；
/// 4. 块内无法填充的空白由占位装饰视图补齐，占位只有两种尺寸：
///    与大号组件同处一行（纵坐标一致）的 2x2 空白使用大号占位，其余空白一律按小尺寸逐格占位。
final class WSDashboardCollectionViewLayout: UICollectionViewLeftAlignedLayout {
    
    /// 空白占位装饰视图的复用标识
    static let gapDecorationKind = "WSDashboardGapDecoration"
    
    /// 空白占位装饰视图的背景色
    var gapColor: UIColor = .secondarySystemGroupedBackground {
        didSet {
            invalidateLayout()
        }
    }
    
    /// 空白占位装饰视图的圆角，默认与小尺寸组件保持一致
    var gapCornerRadius: CGFloat = 16.0 {
        didSet {
            invalidateLayout()
        }
    }
    
    /// 空白占位装饰视图的布局属性缓存，key 为装饰视图的 indexPath
    private var gapLayoutAttributes: [IndexPath: UICollectionViewLayoutAttributes] = [:]
    
    /// 条目布局属性缓存，key 为条目的 indexPath
    private var cellLayoutAttributes: [IndexPath: UICollectionViewLayoutAttributes] = [:]
    
    /// 内容高度（含分区内边距）
    private var contentHeight: CGFloat = 0.0
    
    /// 点击空白占位装饰视图的回调，参数为该空白前一个条目的索引
    var gapDecorationTapHandler: ((IndexPath) -> Void)?
    
    /// 是否隐藏空白占位装饰视图（拖动排序期间隐藏）
    private(set) var isGapDecorationHidden: Bool = false
    
    /// 设置空白占位装饰视图的显隐。
    ///
    /// 隐藏时直接清空缓存，不触发整体失效，避免拖动过程中单元格被重新应用布局属性
    /// 而导致被隐藏的拖动单元格短暂显示；恢复显示由调用方主动失效布局重建装饰视图。
    func setGapDecorationsHidden(_ isHidden: Bool) {
        guard isGapDecorationHidden != isHidden else {
            return
        }
        
        isGapDecorationHidden = isHidden
        if isHidden {
            gapLayoutAttributes.removeAll()
        }
    }
    
    override init() {
        super.init()
        registerGapDecorationView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        registerGapDecorationView()
    }
    
    private func registerGapDecorationView() {
        register(WSDashboardGapDecorationView.self,
                 forDecorationViewOfKind: Self.gapDecorationKind)
    }
    
    override func invalidateLayout() {
        cellLayoutAttributes.removeAll()
        gapLayoutAttributes.removeAll()
        contentHeight = 0.0
        super.invalidateLayout()
    }
    
    /// 上一次布局时的容器尺寸。用于判断容器尺寸是否真正变化
    private var lastLayoutSize: CGSize = .zero
    
    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        /// 仅在容器尺寸变化时重算，滚动引起的偏移变化不触发失效，避免频繁重算。
        /// 与上次布局时的尺寸比较：bounds 在回调时已经更新，不能与 collectionView.bounds 比较
        return newBounds.size != lastLayoutSize
    }
    
    override func prepare() {
        super.prepare()
        lastLayoutSize = collectionView?.bounds.size ?? .zero
        rebuildLayout()
    }
    
    override var collectionViewContentSize: CGSize {
        let width = collectionView?.bounds.width ?? 0.0
        return CGSize(width: width, height: max(contentHeight, 0.0))
    }
    
    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        if let attributes = cellLayoutAttributes[indexPath] {
            return attributes
        }
        
        /// 布局尚未重建（如批量更新中途）时退回流式布局的结果，避免返回空值
        return super.layoutAttributesForItem(at: indexPath)
    }
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard !cellLayoutAttributes.isEmpty else {
            return super.layoutAttributesForElements(in: rect)
        }
        
        /// 保留分区头尾等非条目属性（工作台当前未使用，避免后续扩展时丢失）
        let supplementaryAttributes = (super.layoutAttributesForElements(in: rect) ?? []).filter {
            $0.representedElementCategory != .cell
        }
        
        let itemAttributes = cellLayoutAttributes.values.filter { $0.frame.intersects(rect) }
        let gapAttributes = gapLayoutAttributes.values.filter { $0.frame.intersects(rect) }
        return supplementaryAttributes + itemAttributes + gapAttributes
    }
    
    override func layoutAttributesForDecorationView(ofKind elementKind: String,
                                                    at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard elementKind == Self.gapDecorationKind else {
            return nil
        }
        
        return gapLayoutAttributes[indexPath]
    }
    
    // MARK: - 布局重建
    /// 网格参数：列数与单元格步长（单元格边长 + 间距）
    private struct GridMetrics {
        
        /// 每行的单元格数量
        let columns: Int
        
        /// 单元格步长
        let pitch: CGFloat
    }
    
    /// 网格块快照。块结束后据此生成空白占位
    private struct BlockSnapshot {
        
        /// 块的顶部纵坐标
        let originY: CGFloat
        
        /// 块内单元格的占用情况
        let occupancy: [[Bool]]
        
        /// 块内大号组件的位置。大号占位需要与其同行，不能跨行各占一半
        let largePlacements: [(row: Int, column: Int, columns: Int)]
    }
    
    /// 重新计算全部分区的条目与空白占位
    private func rebuildLayout() {
        cellLayoutAttributes.removeAll()
        gapLayoutAttributes.removeAll()
        contentHeight = 0.0
        
        guard let collectionView = collectionView else {
            return
        }
        
        var sectionOriginY: CGFloat = 0.0
        for section in 0..<collectionView.numberOfSections {
            let itemCount = collectionView.numberOfItems(inSection: section)
            guard itemCount > 0 else {
                continue
            }
            
            let inset = sectionInset(forSection: section)
            let interitem = interitemSpacing(forSection: section)
            let line = lineSpacing(forSection: section)
            let contentWidth = max(collectionView.bounds.width - inset.left - inset.right, 0.0)
            guard contentWidth > 0.0 else {
                continue
            }
            
            var sizes: [CGSize] = []
            sizes.reserveCapacity(itemCount)
            for item in 0..<itemCount {
                sizes.append(sizeForItem(at: IndexPath(item: item, section: section)))
            }
            
            let grid = resolveGridMetrics(sizes: sizes, contentWidth: contentWidth, spacing: interitem)
            let columns = grid.columns
            let pitch = grid.pitch
            
            /// 当前网格块：块内每行的行高都等于一个单元格步长，块之间由自适应组件分隔
            let sectionTop = sectionOriginY + inset.top
            var blockOriginY = sectionTop
            var blockHasItems = false
            var occupancy: [[Bool]] = []
            var blocks: [BlockSnapshot] = []
            /// 当前块内大号组件的位置
            var largePlacements: [(row: Int, column: Int, columns: Int)] = []
            
            /// 已排布条目的索引与位置，用于反推空白前方的条目
            var placedFrames: [(indexPath: IndexPath, frame: CGRect)] = []
            
            /// 空位查找的起始行：小号与中号自该行起向下寻找空位
            var cursorRow = 0
            
            /// 上一个大号所在行与下一个可用列，用于判断两个大号能否并排
            var lastLargeRow: Int?
            var lastLargeNextColumn: Int?
            
            var contentBottom = sectionTop
            
            func ensureRows(_ count: Int) {
                while occupancy.count < count {
                    occupancy.append([Bool](repeating: false, count: columns))
                }
            }
            
            /// 指定区域是否未被占用
            func canPlace(row: Int, column: Int, itemColumns: Int, itemRows: Int) -> Bool {
                guard row >= 0, column >= 0, column + itemColumns <= columns else {
                    return false
                }
                
                for rowIndex in row..<(row + itemRows) {
                    guard rowIndex < occupancy.count else {
                        continue
                    }
                    
                    for columnIndex in column..<(column + itemColumns) where occupancy[rowIndex][columnIndex] {
                        return false
                    }
                }
                
                return true
            }
            
            func occupy(row: Int, column: Int, itemColumns: Int, itemRows: Int) {
                ensureRows(row + itemRows)
                for rowIndex in row..<(row + itemRows) {
                    for columnIndex in column..<(column + itemColumns) {
                        occupancy[rowIndex][columnIndex] = true
                    }
                }
            }
            
            /// 指定行内第一个能放下指定列数的位置
            func firstFreeColumn(inRow row: Int, itemColumns: Int) -> Int? {
                guard row < occupancy.count else {
                    return nil
                }
                
                var column = 0
                while column + itemColumns <= columns {
                    if canPlace(row: row, column: column, itemColumns: itemColumns, itemRows: 1) {
                        return column
                    }
                    
                    column += 1
                }
                
                return nil
            }
            
            func gridFrame(row: Int, column: Int, itemColumns: Int, itemRows: Int) -> CGRect {
                return CGRect(x: inset.left + CGFloat(column) * pitch,
                              y: blockOriginY + CGFloat(row) * pitch,
                              width: CGFloat(itemColumns) * pitch - interitem,
                              height: CGFloat(itemRows) * pitch - interitem)
            }
            
            func appendCellAttributes(for indexPath: IndexPath, itemFrame: CGRect) {
                let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
                attributes.frame = itemFrame
                cellLayoutAttributes[indexPath] = attributes
                
                placedFrames.append((indexPath, itemFrame))
                contentBottom = max(contentBottom, itemFrame.maxY)
            }
            
            /// 结束当前网格块，最后一个自适应组件之后不再有网格块
            func closeBlock() {
                guard blockHasItems else {
                    return
                }
                
                blocks.append(BlockSnapshot(originY: blockOriginY,
                                            occupancy: occupancy,
                                            largePlacements: largePlacements))
                blockHasItems = false
                occupancy = []
                largePlacements = []
                cursorRow = 0
                lastLargeRow = nil
                lastLargeNextColumn = nil
            }
            
            for item in 0..<itemCount {
                let indexPath = IndexPath(item: item, section: section)
                let size = sizes[item]
                
                /// 整行条目（自适应高度）：独占一行并结束当前网格块
                if size.width >= contentWidth - 0.5 {
                    let flexibleOriginY = blockHasItems
                        ? blockOriginY + CGFloat(occupancy.count) * pitch - interitem + line
                        : blockOriginY
                    closeBlock()
                    
                    let flexibleFrame = CGRect(x: inset.left,
                                               y: flexibleOriginY,
                                               width: max(size.width, contentWidth),
                                               height: max(size.height, interitem))
                    appendCellAttributes(for: indexPath, itemFrame: flexibleFrame)
                    blockOriginY = flexibleFrame.maxY + line
                    continue
                }
                
                let itemColumns = min(max(Int(((size.width + interitem) / pitch).rounded()), 1), columns)
                let itemRows = min(max(Int(((size.height + interitem) / pitch).rounded()), 1), 2)
                
                var row = 0
                var column = 0
                
                if itemRows >= 2 {
                    /// 大号：仅在紧跟大号且同行有空位时并排，其余情况一律另起一行
                    if let largeRow = lastLargeRow,
                       let largeNextColumn = lastLargeNextColumn,
                       canPlace(row: largeRow, column: largeNextColumn, itemColumns: itemColumns, itemRows: itemRows) {
                        row = largeRow
                        column = largeNextColumn
                    } else {
                        row = occupancy.count
                        column = 0
                    }
                    
                    occupy(row: row, column: column, itemColumns: itemColumns, itemRows: itemRows)
                    largePlacements.append((row, column, itemColumns))
                    lastLargeRow = row
                    lastLargeNextColumn = column + itemColumns
                } else {
                    /// 小号与中号：自当前行向下寻找空位，找不到时另起一行
                    var scanRow = cursorRow
                    var targetColumn: Int?
                    while scanRow < occupancy.count {
                        if let freeColumn = firstFreeColumn(inRow: scanRow, itemColumns: itemColumns) {
                            row = scanRow
                            targetColumn = freeColumn
                            break
                        }
                        
                        scanRow += 1
                    }
                    
                    if let targetColumn = targetColumn {
                        column = targetColumn
                    } else {
                        row = occupancy.count
                        column = 0
                    }
                    
                    occupy(row: row, column: column, itemColumns: itemColumns, itemRows: itemRows)
                    /// 大号之后插入的小 / 中号会打断并排，避免后续大号填到被截断的区域
                    lastLargeRow = nil
                    lastLargeNextColumn = nil
                }
                
                cursorRow = row
                blockHasItems = true
                appendCellAttributes(for: indexPath,
                                     itemFrame: gridFrame(row: row,
                                                          column: column,
                                                          itemColumns: itemColumns,
                                                          itemRows: itemRows))
            }
            
            closeBlock()
            
            /// 空白占位：大号同行的空白用大号占位，其余空白用小尺寸占位
            if !isGapDecorationHidden {
                var gapIndex = 0
                for block in blocks {
                    for rect in gapRects(in: block.occupancy,
                                         columns: columns,
                                         largePlacements: block.largePlacements) {
                        let gapFrame = CGRect(x: inset.left + CGFloat(rect.column) * pitch,
                                              y: block.originY + CGFloat(rect.row) * pitch,
                                              width: CGFloat(rect.columns) * pitch - interitem,
                                              height: CGFloat(rect.rows) * pitch - interitem)
                        guard gapFrame.width > 0.0, gapFrame.height > 0.0 else {
                            continue
                        }
                        
                        let attributes = WSDashboardGapDecorationAttributes(
                            forDecorationViewOfKind: Self.gapDecorationKind,
                            with: IndexPath(item: gapIndex, section: section)
                        )
                        attributes.frame = gapFrame
                        /// 低于条目层级，仅作为背景占位
                        attributes.zIndex = -1
                        attributes.gapColor = gapColor
                        attributes.gapCornerRadius = gapCornerRadius
                        attributes.previousItemIndexPath = precedingIndexPath(before: gapFrame, in: placedFrames)
                        gapLayoutAttributes[attributes.indexPath] = attributes
                        
                        gapIndex += 1
                    }
                }
            }
            
            contentHeight = max(contentHeight, contentBottom + inset.bottom)
            sectionOriginY = contentHeight
        }
    }
    
    // MARK: - 网格推导
    /// 推导网格列数与单元格步长。
    ///
    /// 非整行条目的宽高都是单元格的整数倍，而最窄的条目可能是 1 格（小号）也可能是 2 格（中号 / 大号），
    /// 因此按「最窄条目占 1 格」与「占 2 格」两种候选步长分别校验，取第一个能容纳全部条目的结果。
    private func resolveGridMetrics(sizes: [CGSize], contentWidth: CGFloat, spacing: CGFloat) -> GridMetrics {
        let gridWidths = sizes.map { $0.width }.filter { $0 > 0.0 && $0 < contentWidth - 0.5 }
        let minimumWidth = gridWidths.min() ?? contentWidth
        
        let candidates: [CGFloat] = [minimumWidth + spacing, (minimumWidth + spacing) / 2.0]
        for pitch in candidates where pitch > 0.0 {
            let columnValue = (contentWidth + spacing) / pitch
            let columns = Int(columnValue.rounded())
            guard columns >= 2, columns % 2 == 0, abs(columnValue - CGFloat(columns)) < 0.25 else {
                continue
            }
            
            let isGridAligned = sizes.allSatisfy { size -> Bool in
                guard size.width > 0.0, size.height > 0.0 else {
                    return true
                }
                
                /// 整行条目宽度与容器一致、高度由组件决定，不参与网格对齐校验
                guard size.width < contentWidth - 0.5 else {
                    return true
                }
                
                return isAlignedToGrid(size.width, pitch: pitch, spacing: spacing, limit: columns)
                    && isAlignedToGrid(size.height, pitch: pitch, spacing: spacing, limit: columns)
            }
            
            if isGridAligned {
                return GridMetrics(columns: columns, pitch: pitch)
            }
        }
        
        /// 兜底：按两列等分
        let columns = 2
        return GridMetrics(columns: columns, pitch: max((contentWidth + spacing) / CGFloat(columns), 1.0))
    }
    
    /// 尺寸是否为单元格步长的整数倍（1 ~ limit 格）
    private func isAlignedToGrid(_ value: CGFloat, pitch: CGFloat, spacing: CGFloat, limit: Int) -> Bool {
        let units = (value + spacing) / pitch
        let rounded = units.rounded()
        return abs(units - rounded) < 0.25 && rounded >= 1.0 && rounded <= CGFloat(limit)
    }
    
    // MARK: - 空白占位计算
    /// 计算网格块内的空白占位矩形。占位只有两种尺寸：
    ///
    /// - 大号占位：2x2，且纵坐标与其所在行的大号组件一致，不会出现「一半在上面、一半在下面」；
    /// - 小号占位：其余空白逐格使用 1x1 占位，不再出现横向或纵向的中号占位。
    private func gapRects(in occupancy: [[Bool]],
                          columns: Int,
                          largePlacements: [(row: Int, column: Int, columns: Int)]) -> [(row: Int, column: Int, columns: Int, rows: Int)] {
        /// 复制一份占用情况，大号占位生成后同步标记，避免重复占位
        var freeCells = occupancy
        var rects: [(row: Int, column: Int, columns: Int, rows: Int)] = []
        
        /// 大号占位：与大号同行且该 2x2 区域完全空白
        for large in largePlacements {
            var column = large.column + large.columns
            while column + 2 <= columns {
                if isFreeArea(freeCells, row: large.row, column: column, itemColumns: 2, itemRows: 2) {
                    rects.append((large.row, column, 2, 2))
                    occupyArea(&freeCells, row: large.row, column: column, itemColumns: 2, itemRows: 2)
                }
                
                column += 2
            }
        }
        
        /// 其余空白按小尺寸逐格占位
        for row in 0..<freeCells.count {
            for column in 0..<columns where !freeCells[row][column] {
                rects.append((row, column, 1, 1))
            }
        }
        
        /// 按行、列排序，保证占位视图的索引稳定
        return rects.sorted { lhs, rhs in
            if lhs.row != rhs.row {
                return lhs.row < rhs.row
            }
            
            return lhs.column < rhs.column
        }
    }
    
    /// 指定区域是否完全空白
    private func isFreeArea(_ cells: [[Bool]],
                            row: Int,
                            column: Int,
                            itemColumns: Int,
                            itemRows: Int) -> Bool {
        let columnCount = cells.first?.count ?? 0
        guard row >= 0, column >= 0, column + itemColumns <= columnCount else {
            return false
        }
        
        for rowIndex in row..<(row + itemRows) {
            guard rowIndex < cells.count else {
                return false
            }
            
            for columnIndex in column..<(column + itemColumns) where cells[rowIndex][columnIndex] {
                return false
            }
        }
        
        return true
    }
    
    /// 将指定区域标记为已占用
    private func occupyArea(_ cells: inout [[Bool]],
                            row: Int,
                            column: Int,
                            itemColumns: Int,
                            itemRows: Int) {
        let columnCount = cells.first?.count ?? 0
        for rowIndex in row..<(row + itemRows) where rowIndex < cells.count {
            for columnIndex in column..<(column + itemColumns) where columnIndex < columnCount {
                cells[rowIndex][columnIndex] = true
            }
        }
    }
    
    /// 空白区域左侧紧邻的条目索引；左侧没有条目时取上方最近的条目
    private func precedingIndexPath(before frame: CGRect,
                                    in placed: [(indexPath: IndexPath, frame: CGRect)]) -> IndexPath? {
        let leftCandidates = placed.filter { item in
            item.frame.maxX <= frame.minX + 0.5
                && item.frame.maxY > frame.minY + 0.5
                && item.frame.minY < frame.maxY - 0.5
        }
        
        if let candidate = leftCandidates.max(by: { $0.frame.maxX < $1.frame.maxX }) {
            return candidate.indexPath
        }
        
        return placed.filter { $0.frame.maxY <= frame.minY + 0.5 }
            .max(by: { lhs, rhs in
                if abs(lhs.frame.maxY - rhs.frame.maxY) > 0.5 {
                    return lhs.frame.maxY < rhs.frame.maxY
                }
                
                return lhs.indexPath.item < rhs.indexPath.item
            })?
            .indexPath
    }
    
    // MARK: - 分区参数
    /// 分区内边距。优先取代理回调，保证与条目尺寸的来源一致
    private func sectionInset(forSection section: Int) -> UIEdgeInsets {
        guard let collectionView = collectionView,
              let delegate = collectionView.delegate as? UICollectionViewDelegateFlowLayout else {
            return self.sectionInset
        }
        
        return delegate.collectionView?(collectionView,
                                        layout: self,
                                        insetForSectionAt: section) ?? self.sectionInset
    }
    
    /// 分区内条目间距。优先取代理回调，保证与条目尺寸的来源一致
    private func interitemSpacing(forSection section: Int) -> CGFloat {
        guard let collectionView = collectionView,
              let delegate = collectionView.delegate as? UICollectionViewDelegateFlowLayout else {
            return self.minimumInteritemSpacing
        }
        
        return delegate.collectionView?(collectionView,
                                        layout: self,
                                        minimumInteritemSpacingForSectionAt: section) ?? self.minimumInteritemSpacing
    }
    
    /// 分区内行间距。优先取代理回调，保证与条目尺寸的来源一致
    private func lineSpacing(forSection section: Int) -> CGFloat {
        guard let collectionView = collectionView,
              let delegate = collectionView.delegate as? UICollectionViewDelegateFlowLayout else {
            return self.minimumLineSpacing
        }
        
        return delegate.collectionView?(collectionView,
                                        layout: self,
                                        minimumLineSpacingForSectionAt: section) ?? self.minimumLineSpacing
    }
    
    /// 条目尺寸。优先取代理回调，保证与网格布局的计算结果一致
    private func sizeForItem(at indexPath: IndexPath) -> CGSize {
        guard let collectionView = collectionView,
              let delegate = collectionView.delegate as? UICollectionViewDelegateFlowLayout,
              let size = delegate.collectionView?(collectionView, layout: self, sizeForItemAt: indexPath) else {
            return itemSize
        }
        
        return size
    }
}

// MARK: - 空白占位装饰视图
/// 空白占位装饰视图。用于填充网格内剩余的空白区域，点击后可在对应位置添加组件。
final class WSDashboardGapDecorationView: UICollectionReusableView {
    
    /// 虚线边框
    private lazy var borderLayer: TPBorderLayer = {
        let borderLayer = TPBorderLayer()
        /// 灰色虚线
        borderLayer.lineColor = .systemGray3
        borderLayer.lineDashValues = [4.0, 4.0]
        /// 内缩半个线宽（TPBorderLayer 线宽固定为 1.0），避免描边被裁掉
        borderLayer.padding = UIEdgeInsets(value: 0.5)
        return borderLayer
    }()
    
    /// 空白区域前一个条目的索引
    private var previousItemIndexPath: IndexPath?
    
    /// 点击手势
    private lazy var tapGesture: UITapGestureRecognizer = {
        return UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .clear
        clipsToBounds = true
        /// 支持点击空白区域，在对应位置添加组件
        isUserInteractionEnabled = true
        addGestureRecognizer(tapGesture)
        layer.addSublayer(borderLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        /// 边框圆角与占位视图保持一致
        borderLayer.cornerRadius = layer.cornerRadius
        borderLayer.frame = bounds
    }
    
    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        
        guard let attributes = layoutAttributes as? WSDashboardGapDecorationAttributes else {
            return
        }
        
        previousItemIndexPath = attributes.previousItemIndexPath
        backgroundColor = attributes.gapColor
        layer.cornerRadius = attributes.gapCornerRadius
        layer.cornerCurve = .continuous
        /// 圆角变化后重绘边框路径
        setNeedsLayout()
    }
    
    /// 点击空白占位视图，通知布局对象所在空白对应的前一个条目
    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let indexPath = previousItemIndexPath,
              let layout = enclosingDashboardLayout else {
            return
        }
        
        layout.gapDecorationTapHandler?(indexPath)
    }
    
    /// 向上查找所属的工作台布局
    private var enclosingDashboardLayout: WSDashboardCollectionViewLayout? {
        var currentView = superview
        while let view = currentView {
            if let collectionView = view as? UICollectionView {
                return collectionView.collectionViewLayout as? WSDashboardCollectionViewLayout
            }
            
            currentView = view.superview
        }
        
        return nil
    }
}

// MARK: - 空白占位装饰视图布局属性
/// 携带空白占位视图外观配置的布局属性
final class WSDashboardGapDecorationAttributes: UICollectionViewLayoutAttributes {
    
    var gapColor: UIColor = .clear
    var gapCornerRadius: CGFloat = 0.0
    
    /// 空白区域左侧紧邻条目的索引。点击空白时用于定位「在哪个插件之后」添加组件
    var previousItemIndexPath: IndexPath?
    
    override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone) as! WSDashboardGapDecorationAttributes
        copy.gapColor = gapColor
        copy.gapCornerRadius = gapCornerRadius
        copy.previousItemIndexPath = previousItemIndexPath
        return copy
    }
    
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? WSDashboardGapDecorationAttributes else {
            return false
        }
        
        return super.isEqual(object) &&
            gapColor == other.gapColor &&
            gapCornerRadius == other.gapCornerRadius &&
            previousItemIndexPath == other.previousItemIndexPath
    }
}
