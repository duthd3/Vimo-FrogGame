//
//  Terrain.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/25.
//

import Foundation

class Terrain: GameObject {

    var direction: DirectionType?
    
    init(center: CGPoint, size: CGSize, direction: DirectionType?) {
        super.init(center: center, size: size)
        self.direction = direction
    }
    // 센터에 맞는 프레임 갖도록
    var frame: CGRect {
        return CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height)
    }
    
    func isSafe(for frog: Frog) -> Bool {
        return true
    }
    
    // 착지를 했는지
    func isLanded(frog: Frog) -> Bool {
        return self.frame.contains(frog.center)
    }
}
