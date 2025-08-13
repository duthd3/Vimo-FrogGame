//
//  Frog.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/24.
//

import Foundation

final class Frog: GameMovableObject {
    var isFirstJump = true
    // 탑승하고 있는 물체가 있는지
    
    // 개구리 점프
    func jump(distance: CGFloat) {
        // 방향에 따라 위치 변경
        if isFirstJump { // 첫 점프일
            center.y -= distance / 2 + 20
            isFirstJump = false
        } else { // 첫 점프가 아닐경우
            center.y -= distance
        }

    }
    
    func move(position: CGPoint) {
        center = position
    }
    
//    // 탑승 판단
//    func decideToRide(on terrain: Terrain) {
//        // 강이 아니면 무시
//        guard let river = terrain as? River else { return }
//        
//        // 강이면? 탑승 가능한 객체가 있는지 확인
//        if let object = river.movableObjectToRide(for: self) {
//            board(movableObject: object)
//        }
//    }
}

