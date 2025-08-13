//
//  Crocodile.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/26.
//

import Foundation
import UIKit

final class Crocodile: GameMovableObject {
    // 몸통 프레임
    private var bodyFrame: CGRect {
        CGRect(x: center.x - 20 , y: center.y - size.height / 2, width: 40, height: size.height)
    }
    
    init(center: CGPoint, velocity: CGFloat) {
          super.init(center: center, size: CGSize(width: 120, height: 40), velocity: velocity)
      }
    
    func getBodyFrame() -> CGRect {
        return bodyFrame
    }
    // 몸통과 충돌
    private func collideWithBody(frog: Frog) -> Bool {
        return bodyFrame.intersects(frog.hitBox)
    }
    // 악어의 isColliding을 몸통과 충돌로 오버라이딩
    override func isColliding(other: GameCollidableObject) -> Bool {
        return collideWithBody(frog: other as! Frog)
    }
}
