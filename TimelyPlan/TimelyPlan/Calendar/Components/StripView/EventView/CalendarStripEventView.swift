//
//  CalendarStripEventView.swift
//  TimelyPlan
//
//  Created by caojun on 2025/4/26.
//

import Foundation
import UIKit

class CalendarStripEventView: UIView {
    
    struct Constants {
        static let cornerRadius = 2.0
        
        static let lineLayerWidth = 3.0
        
        /// 最小内容宽度
        static let minimumContentWidth = 40.0
        
        static let nameLabelFont = UIFont.systemFont(ofSize: 10, weight: .bold)
        
        /// 来源图标尺寸
        static let sourceIconSize = CGSize(width: 12.0, height: 12.0)
        
        /// 来源图标与名称之间的间距
        static let sourceIconSpacing = 2.0
    }
    
    var contentOffset: CGPoint = .zero {
        didSet {
            updateContentFrame()
        }
    }

    /// 名称字体
    var nameLabelFont: UIFont {
        get {
            return nameLabel.font
        }

        set {
            nameLabel.font = newValue
            updateNameLabel()
        }
    }
    
    let event: CalendarEvent
    
    let path: CalendarEventPath

    /// 线条图层
    private let lineLayer = CALayer()
    
    /// 事项来源图标
    private let sourceIconView: TPImageView = {
        let imageView = TPImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 名称标签
    private let nameLabel = UILabel()
    
    let foregroundColor: UIColor
    
    init(event: CalendarEvent, path: CalendarEventPath) {
        self.event = event
        self.path = path
        self.foregroundColor = CalendarEventColor.foregroundColor(for: event.color)
        super.init(frame: .zero)
        backgroundColor = CalendarEventColor.backgroundColor(for: event.color)
        layer.cornerRadius = Constants.cornerRadius
        layer.masksToBounds = true
        layer.addSublayer(lineLayer)
        lineLayer.backgroundColor = event.color.cgColor
        
        sourceIconView.image = resGetImage(event.sourceIconName)
        sourceIconView.updateImage(withColor: foregroundColor)
        addSubview(sourceIconView)
        
        nameLabel.lineBreakMode = .byClipping
        nameLabel.textColor = foregroundColor
        nameLabel.font = Constants.nameLabelFont
        addSubview(nameLabel)
        updateNameLabel()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        executeWithoutAnimation {
            self.lineLayer.frame = CGRect(x: 0.0,
                                          y: 0.0,
                                          width: Constants.lineLayerWidth,
                                          height: self.bounds.height)
        }

        updateContentFrame()
    }

    private func updateNameLabel() {
        let title = event.title ?? resGetString("Untitled")
        let font = nameLabel.font ?? Constants.nameLabelFont
        if event.isCompleted {
            nameLabel.attributed.text = "\(title, .font(font), .strikethrough(.single, color: foregroundColor))"
        } else {
            nameLabel.text = title
        }
    }
    
    /// 更新内容布局
    private func updateContentFrame() {
        let layoutFrame = bounds.inset(by: UIEdgeInsets(horizontal: 5.0))
        var originX = contentOffset.x + 5.0
        clampValue(&originX, layoutFrame.minX, layoutFrame.maxX - Constants.minimumContentWidth)
        
        /// 来源图标与名称文本垂直居中对齐
        let iconSize = Constants.sourceIconSize
        sourceIconView.isHidden = sourceIconView.image == nil
        sourceIconView.frame = CGRect(x: originX,
                                      y: (bounds.height - iconSize.height) / 2.0,
                                      width: iconSize.width,
                                      height: iconSize.height)
        
        let nameLabelX = originX + sourceIconAdvance
        nameLabel.frame = CGRect(x: nameLabelX,
                                 y: 0.0,
                                 width: max(0.0, layoutFrame.maxX - nameLabelX),
                                 height: bounds.height)
    }
    
    /// 来源图标占用的横向宽度（无图标时不占用）
    private var sourceIconAdvance: CGFloat {
        guard !sourceIconView.isHidden else {
            return 0.0
        }
        
        return Constants.sourceIconSize.width + Constants.sourceIconSpacing
    }
}
