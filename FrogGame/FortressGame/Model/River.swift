//
//  River.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/26.
//

import Foundation
import UIKit


final class River: Terrain {
    // 통나무와 악어를 관리하기 위한 배열
    // 강은 강 위에서 움직이는 객체들을 관리한다.
    private var movableObjects: [GameMovableObject] = []
    var velocity: CGFloat = CGFloat.random(in: 0.5...1.0)
    
    override init(center: CGPoint, size: CGSize, direction: DirectionType?) {
        super.init(center: center, size: size, direction: direction)
        createMovableObject()
    }
    
    override func isSafe(for frog: Frog) -> Bool {
        // 개구리가 강위에서 움직이는 객체와 충돌을 했을 경우는 안전한다고 판단 => 위험한지 안전한지만 판단(탑승과는 관련없음)
        return movableObjects.contains(where: { $0.isColliding(other: frog) })
    }
    // 움직이는 객체 생성(통나무, 악어)
    func createMovableObject() {
        
        let x = direction == .right ?  -60 : UIScreen.main.bounds.width + 60
        let y = 0.0
        
        if Bool.random() {
            let log = Log(center: CGPoint(x: x, y: y), velocity: velocity)
            movableObjects.append(log)
        }
        let crocodile = Crocodile(center: CGPoint(x: direction == .right ? x - 160 : x + 160, y: y), velocity: velocity)
        
        movableObjects.append(crocodile)
    }
    // 가지고 있는 통나무 이동
    func moveMovableObjects() {
        for object in movableObjects {
            if let direction = self.direction {
                object.move(direction: direction)
                object.velocity = velocity
            }
        }
    }
    
    func getMovableObjects() -> [GameMovableObject] {
        return movableObjects
    }
    
    func clearObject() {
        movableObjects.removeAll()
    }
    // 개구리가 탈 물체가 있는지 판단 => 강위에서 발생하는 상호작용 이므로 강이 판단을 한다.
    func movableObjectToRide(for frog: Frog) -> GameMovableObject? {
        return movableObjects.first(where: { $0.isColliding(other: frog) })
    }
}
