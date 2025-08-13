//
//  Land.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/26.
//

import Foundation

final class Land: Terrain {
    // 육지는 충돌 가능한 객체를 관리한다.
    private var collidableObjects: [GameCollidableObject] = []
    
    override init(center: CGPoint, size: CGSize, direction: DirectionType?) {
        super.init(center: center, size: size, direction: direction)
        createObjects()
    }
    override func isSafe(for frog: Frog) -> Bool {
        return !collidableObjects.contains(where: { $0.isColliding(other: frog) })
    }
    
    func createObjects() {
        for i in 0...2 {
            let snake = Snake(center: CGPoint(x: 0, y: 0), size: CGSize(width: 40, height: 40))
            collidableObjects.append(snake)
        }
    }
    
    func getObjects() -> [GameCollidableObject] {
        return collidableObjects
    }
    
    func clearObjects() {
        collidableObjects.removeAll()
    }
    
    func addObject(snake: Snake) {
        collidableObjects.append(snake)
    }
}
