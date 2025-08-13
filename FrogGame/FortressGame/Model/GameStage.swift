//
//  GameStage.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/24.
//

import Foundation

// 정적인 상태 변경 케이스
enum GameStatusEvent {
    case stageChanged(stage: Int)
    case lifeChanged(life: Int)
    case endGame
}
// 동적인 상태 변경 케이스
enum GameObjectEvent {
    case create(object: GameObject)
    case remove(object: GameObject)
    case positionChanged(object: GameObject, newPosition: CGPoint)
}

final class GameStage {
    private var stage: Int = 0
    private var life: Int = 3 {
        didSet {
            if life == 0 {
                endGame()
            } else if life == -1 {
                restart()
            }
        }
    }
    private var frog: Frog?
    // 화면의 뷰를 어떤 타입들로 배치할지(강강육지육지, 육지강강육지 등)
    private var moveRiverTimer: Timer?
    private var moveFrogTimer: Timer?
    // 지형 정보 배열
    private var terrainArray: [Terrain] = []
    // 목표지점 정보 배열
    private var targetZoneArray: [TargetZone] = []
    
    // 게임의 스테이지 상태 변화(점수 상태, 목숨 상태, 게임 종료 상턔변화) - 정적인 상태
    var onGameStatusChanged: ((GameStatusEvent) -> Void)?
    // 게임의 실질적인 객체들의 상태 변화(뱀, 악어, 통나무 등의 상태변화) - 동적인 상태
    var onGameObjectChanged: ((GameObjectEvent) -> Void)?
    
    init() {
        createTerrain()
    }
    // 지형 배열에 지형 데이터 추가(순서에 맞게 지형이 생성됨)
    private func createTerrain() {
        for i in 0...6 {
            if i % 2 == 0 {
                // 각각 새 인스턴스로 만들기
                terrainArray.append(River(center: .zero, size: .zero, direction: .left))
                terrainArray.append(River(center: .zero, size: .zero, direction: .right))
            } else {
                // 각각 새 인스턴스로 만들기
                terrainArray.append(Land(center: .zero, size: .zero, direction: nil))
            }
        }
    }
    // 게임시작 -> 게임에 필요한 객체들 data 생성
    func gameStart(position: CGPoint) {
        // 개구리 생성
        createFrog(position: position)
        // 목표지점
        createTargetZone()
        // 지형생성
        createGameObject()
        // 루프 타이머 작동
        moveRiverTimer = Timer.scheduledTimer(withTimeInterval: 1 / 60, repeats: true) { _ in
            self.moveRiver()
            //self.moveFrog()
            //self.moveFrog(object: nil)
        }
    }
    
    private func createTargetZone() {
        // target Zone은 최대 5개까지
        for _ in 0...Int.random(in: 2...4) {
            let targetZone = TargetZone(center: CGPoint(x: 0, y: 0), size: CGSize(width: 40, height: 60))
            
            targetZoneArray.append(targetZone)
            onGameObjectChanged?(.create(object: targetZone))
        }
    }
    // 강과 육지에서 관리하는 객체들이 생성됨을 VC에게 알림
    private func createGameObject() {
        for terrain in terrainArray {
            if let terrain = terrain as? River {

                let objects = terrain.getMovableObjects()
                for object in objects {
                    onGameObjectChanged?(.create(object: object))
                }
            } else if let terrain = terrain as? Land {
                let objects = terrain.getObjects()
                for object in objects {
                    onGameObjectChanged?(.create(object: object))
                }
            }
        }
    }
    
    func getTargetZoneArray() -> [TargetZone] {
        return targetZoneArray
    }
    
    func jumpFrog(jumpDistanceValue: CGFloat) {
        guard let frog = frog else { return }
        frog.jump(distance: jumpDistanceValue)
        moveFrogTimer?.invalidate()
        moveFrogTimer = nil
        let position = frog.center
        onGameObjectChanged?(.positionChanged(object: frog, newPosition: position))

        // 터레인의 종류는 육지와 강
        for terrain in terrainArray {
            if terrain.isLanded(frog: frog) {// 개구리가 착지했다면
                if !terrain.isSafe(for: frog) { // 개구리가 안전하지 않다면(강, 뱀, 악어 머리, 꼬리)
                    // 개구리 제거
                    life -= 1
                    onGameStatusChanged?(.lifeChanged(life: life))
                    onGameObjectChanged?(.remove(object: frog))
                } else {
                    if let terrain = terrain as? River {
                        // 강아 개구리가 탈만한 물체가 있는지?
                        if let movableObject = terrain.movableObjectToRide(for: frog) { // 충돌한 물체가 있긴해 알려줄게.
                            moveFrogTimer = Timer.scheduledTimer(withTimeInterval: 1 / 60 , repeats: true) { [self] _ in
                                // 있구나. 개구리야 이동하면 돼
                                moveFrog(object: movableObject)
                            }
                        }
                    }
                }
            }
        }
        // 개구리가 점프 할 때 마다 목표지점에 도착 했는지 확인
        targetZoneCollisionCheck()
    }
    
    private func moveFrog(object: GameMovableObject) {
        if let frog = frog {
            frog.move(position: object.center)
            onGameObjectChanged?(.positionChanged(object: frog, newPosition: frog.center))
        }
    }
    
    func getFrog() -> Frog {
        return frog!

    }
    
    func getTerrainArray() -> [Terrain] {
        return terrainArray
    }
    
    private func createFrog(position: CGPoint) {
        frog = Frog(center: position, size: CGSize(width: 20, height: 20), velocity: nil)
        onGameObjectChanged?(.create(object: frog!))
    }
    
    // 목표지점 충돌검사
    private func targetZoneCollisionCheck() {
        for targetZone in targetZoneArray {
            if let frog = frog {
                if frog.isColliding(other: targetZone) { // 목표지점과 충돌 할 경우
                    stage += 1 // 스테이지 증가
                    onGameStatusChanged?(.stageChanged(stage: stage))
                    for terrain in terrainArray {
                        if let terrain = terrain as? River {
                            terrain.velocity += 1.0 // 강의 속도 증가
                            
                            // 악어 통나무 초기화(랜덤하게 새로 생성하기 위해서)
                            var objects = terrain.getMovableObjects()
                            for object in objects {
                                onGameObjectChanged?(.remove(object: object))
                            }
                            terrain.clearObject()
                            terrain.createMovableObject()
                            
                            objects = terrain.getMovableObjects()
                            
                            for object in objects {
                                onGameObjectChanged?(.create(object: object))
                            }
                        } else if let terrain = terrain as? Land {
                            for _ in 1...Int.random(in: 2...4) {
                                // 뱀은 각 육지 마다 랜덤한 갯수만큼 추가
                                let snake = Snake(center: CGPoint(x: 0, y: 0), size: CGSize(width: 40, height: 40))
                                terrain.addObject(snake: snake)
                                onGameObjectChanged?(.create(object: snake))
                            }
                        }
                    }
                    onGameObjectChanged?(.remove(object: frog))
                }
            }
        }
    }
    // 강위의 통나무 이동
    private func moveRiver() {
        for terrain in terrainArray {
            guard let river = terrain as? River else { continue } // 강이라면
             
            let objects = river.getMovableObjects()
            
            // 강이 통나무를 이동시킴.
            river.moveMovableObjects()
            
            for object in objects {
                onGameObjectChanged?(.positionChanged(object: object, newPosition: object.center))
            }
        }
    }
    
//    private func moveFrog() {
//        if let frog = frog {
//            frog.updatePositionRiding()
//            onGameObjectChanged?(.positionChanged(object: frog, newPosition: frog.center))
//        }
//    }
//    
//    private func moveFrog(object: GameMovableObject?) {
//        if let object = object {
//            if self.frog!.riding {
//                timer2?.invalidate()
//                timer2 = nil
//                timer2 = Timer.scheduledTimer(withTimeInterval: 1 / 60 , repeats: true) { [self] _ in
//                    self.frog?.center = object.center
//                    onGameObjectChanged?(.positionChanged(object: frog!, newPosition: frog!.center))
//                }
//            }
//        }
//    }
    
    // 게임종료
    private func endGame() {
        // TODO: - 게임 종료 알리기
        onGameStatusChanged?(.endGame)
        moveRiverTimer?.invalidate()
        moveRiverTimer = nil
    }
    
    func restart() {
        life = 3
        // 필요 객체들 초기화 후 다시 생성
        onGameStatusChanged?(.lifeChanged(life: 3))
        for terrain in terrainArray {
            if let land = terrain as? Land {
                var snakes = land.getObjects()
                for snake in snakes {
                    onGameObjectChanged?(.remove(object: snake))
                }
                
                land.clearObjects()
                land.createObjects()
                
                snakes = land.getObjects()
                for snake in snakes {
                    onGameObjectChanged?(.create(object: snake))
                }
            } else if let river = terrain as? River {
                river.velocity -= CGFloat(stage)
               
                var objects = river.getMovableObjects()
                
                for object in objects {
                    onGameObjectChanged?(.remove(object: object))
                }
                
                river.clearObject()
                river.createMovableObject()
                
                objects = river.getMovableObjects()

                for object in objects {
                    onGameObjectChanged?(.create(object: object))
                }
            }
        }
        // 스테이지가 올라가서 속도증가분을 다 내리고 난 다음에 stage 초기화
        // score가 결국 스테이지 올라간 개수니깐
        stage = 0
        onGameStatusChanged?(.stageChanged(stage: 0))
        moveRiverTimer = Timer.scheduledTimer(withTimeInterval: 1 / 60, repeats: true) { _ in
            self.moveRiver()
          //  self.moveFrog()
        }
    }
}



