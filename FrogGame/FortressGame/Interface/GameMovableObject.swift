//
//  File.swift
//  FortressGame
//
//  Created by yeosong on 6/29/25.
//

import Foundation
import UIKit

class GameMovableObject: GameCollidableObject {
    var velocity: CGFloat?
    
    init(center: CGPoint, size: CGSize, velocity: CGFloat?) {
        self.velocity = velocity
        super.init(center: center, size: size)
    }
    
    func move(direction: DirectionType) {
        switch direction {
        case .left:
            center.x -= velocity!
            if center.x + size.width / 2 < 0 {
                center.x = UIScreen.main.bounds.width + size.width / 2
            }
        case .right:
            center.x += velocity!
            if center.x - size.width / 2 > UIScreen.main.bounds.width {
                center.x = -size.width / 2
            }
        }
    }

}
