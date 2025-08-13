//
//  GroundView.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/05.
//

import UIKit

final class GroundView: UIView {
    
    private let shapeLayer = CAShapeLayer()
    private var groundPoints: [CGPoint] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        drawGroundPath()
    }

    private func setup() {
        layer.addSublayer(shapeLayer)
    }

    func updateGround(with points: [CGPoint]) {
        self.groundPoints = points
        drawGroundPath()
    }
    
    func drawGroundPath() {
        guard groundPoints.count > 1 else { return }

             let path = UIBezierPath()
             let height = bounds.height

             path.move(to: CGPoint(x: 0, y: height))
             path.addLine(to: groundPoints[0])

             for i in 0..<groundPoints.count - 1 {
                 let mid = CGPoint(
                     x: (groundPoints[i].x + groundPoints[i + 1].x) / 2,
                     y: (groundPoints[i].y + groundPoints[i + 1].y) / 2
                 )
                 path.addQuadCurve(to: mid, controlPoint: groundPoints[i])
             }

             path.addQuadCurve(
                 to: groundPoints.last!,
                 controlPoint: CGPoint(
                     x: (groundPoints[groundPoints.count - 2].x + groundPoints.last!.x) / 2,
                     y: (groundPoints[groundPoints.count - 2].y + groundPoints.last!.y) / 2
                 )
             )

             path.addLine(to: CGPoint(x: bounds.width, y: height))
             path.close()

             shapeLayer.path = path.cgPath
             shapeLayer.fillColor = UIColor.brown.cgColor
    }
}
