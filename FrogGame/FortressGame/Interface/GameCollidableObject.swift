//
//  GameCollidableObject.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/25.
//

import Foundation

class GameCollidableObject: GameObject {
    // 충돌 가능한 객체의 충돌 범위 = 해당 객체의 크기
    var hitBox: CGRect {
        CGRect(
            // 왼쪽 위부터 시작하기 때문에
            x: center.x - size.width / 2,
            y: center.y - size.height / 2 ,
            width: size.width,
            height: size.height
        )
    }
    // hitbox의 교차를 충돌로 정의
    func isColliding(other: GameCollidableObject) -> Bool {
        return self.hitBox.intersects(other.hitBox)
    }
}

