//
//  Frog 2.swift
//  FortressGame
//
//  Created by yeosong on 6/28/25.
//


import Foundation

final class Frog: GameCollidableObject {
    var center: CGPoint
    var isFirstJump = true
    var ridingLog: GameCollidableObject?
    private(set) var size = CGSize(width: 20, height: 20)

    init(center: CGPoint) {
        self.center = center
    }
    // 개구리 점프 
    func jump(distance: CGFloat) {
        // 방향에 따라 위치 변경
        if isFirstJump { // 첫 점프일
            center.y -= distance / 2 + 20
            isFirstJump = false
        } else { // 첫 점프가 아닐경우
            center.y -= distance

        }
        // 점프하면 통나무에서 내림
        ridingLog = nil
    }
    
    // 탑승중 이동
    func updatePositionRiding() {
        // 탑승중인 물체가 있다면 통나무와 같이 이동
        guard let log = ridingLog else { return }
        center.x = log.center.x
    }
    // 통나무, 악어 몸통과 충돌하면 탄다.
    func board(collidableObject: GameCollidableObject) {
        self.ridingLog = collidableObject
    }
}