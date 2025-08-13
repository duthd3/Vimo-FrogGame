//
//  GameViewController.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/05/12.
//

import UIKit

// 게임 스테이지로 부터 상태변화를 전달받을 콜백함수 -> 뷰 갱신
// 사용자 입력
final class GameViewController: UIViewController { // 상속을 받을 이유가 없을것으로 예상. final 접근제한자
    let gameView = GameView()
    let gameStage = GameStage()
    // 지형 뷰의 개수를 알아야 개구리 점프 위치 계산 가능 하기에 분리
    var terrainViews: [UIView] = []
    // 지형을 제외한 나머지 동적인 뷰 관리 배열
    private var viewArray = [ObjectIdentifier: UIView]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // 지형 생성
        setupStageViews()
 
        gameView.jumpButton.addTarget(self, action: #selector(jumpButtonTapped), for: .touchUpInside)
        gameView.restartButton.addTarget(self, action: #selector(restartButtonTapped), for: .touchUpInside)

        // 게임의 상태가 변경될 경우(점수 상태, 목숨 상태, 게임 상태) - 정적인 상태
        gameStage.onGameStatusChanged = { [weak self] event in
            guard let self = self else { return }
            switch event {
            case .stageChanged(let stage): // 점수 상태 변경
                self.gameView.stageLabel.text = "Stage: \(stage)"
                
            case .lifeChanged(let life): // 목숨 상태 변경
                self.gameView.lifeLabel.text = "Life: \(life)"
                
            case .endGame: // 게임 종료
                self.gameView.bringSubviewToFront(self.gameView.restartView)
                self.gameView.restartView.isHidden = false
            }
        }
        
        // 게임의 실질적인 object 상태가 변경될 경우(개구리 생성, 악어 이동, 통나무 이동, 뱀 제거 등) - 동적인 상태
        gameStage.onGameObjectChanged = { [weak self] event in
            guard let self = self else { return }
            switch event {
            case .create(let object):
                // MARK: - 개구리 생성
                if let frog = object as? Frog {
                    let view = self.gameView.frogView
                    view.frame.size = frog.size
                    view.center = frog.center
                    self.gameView.addSubview(view)
                    
                    // MARK: - 뱀 생성
                } else if let snake = object as? Snake {
                    guard let land = self.findLand(for: snake) else { return }

                    let snakeView = UIImageView(image: UIImage(named: "Snake"))
                    snakeView.frame.size = snake.size

                    let x = CGFloat.random(in: 20..<land.bounds.width - 20)
                    let y = land.bounds.height / 2
                    let localCenter = CGPoint(x: x, y: y)
                    snakeView.center = localCenter
                    land.addSubview(snakeView)

                    // gameView 기준 위치로 변환
                    let globalCenter = land.convert(localCenter, to: self.gameView)
                    snake.center = globalCenter
                    self.viewArray[ObjectIdentifier(snake)] = snakeView
                    // MARK: - 목표지점 생성
                } else if let targetZone = object as? TargetZone {
                    // gameView위에 배치되기 때문에 좌표계 변환 필요 없음!
                    let targetZoneView = UIView()
                    targetZoneView.backgroundColor = .yellow
                    targetZoneView.layer.borderWidth = 1
                    
                    let position = CGPoint(x: CGFloat.random(in: targetZone.size.width...Constants().width), y: 20)
                    
                    targetZone.center = position
                    targetZoneView.center = targetZone.center
                    targetZoneView.frame.size = targetZone.size
                    
                    self.viewArray[ObjectIdentifier(targetZone)] = targetZoneView
                    
                    self.gameView.addSubview(targetZoneView)
                  // MARK: - 통나무 생성
                } else if let log = object as? Log {
                    // 좌표계변환 필요
                    guard let river = self.findRiver(for: log) else { return }

                    let logView = UIImageView(image: UIImage(named: "Log"))
                    logView.frame.size = log.size
                    
                    let localY = river.bounds.height / 2
                    let localX = log.center.x // 이미 GameStage에서 설정된 x값 사용
                    let localCenter = CGPoint(x: localX, y: localY)
                    logView.center = localCenter
                    
                    let globalCenter = river.convert(localCenter, to: self.gameView)
                    log.center = globalCenter
                    
                    river.addSubview(logView)
                    self.viewArray[ObjectIdentifier(log)] = logView
                } else if let crocodile = object as? Crocodile {
                    // 좌표계변환 필요
                    guard let river = self.findRiver(for: crocodile) else { return }

                    let crocodileView = UIImageView(image: UIImage(named: "Crocodile"))
                    crocodileView.frame.size = crocodile.size
                
                    let localY = river.bounds.height / 2
                    let localX = crocodile.center.x // 이미 GameStage에서 설정된 x값 사용
                    let localCenter = CGPoint(x: localX, y: localY)
                    crocodileView.center = localCenter
                    
                    let globalCenter = river.convert(localCenter, to: self.gameView)
                    crocodile.center = globalCenter
                    
                    
                    let crocodileBodyView = UIView()
                    crocodileBodyView.frame.size = crocodile.getBodyFrame().size
                    crocodileBodyView.center = CGPoint(x: crocodile.size.width / 2, y: crocodile.size.height / 2)
                    crocodileBodyView.backgroundColor = .blue.withAlphaComponent(0.3)
                    
                    crocodileView.addSubview(crocodileBodyView)
                    
                    river.addSubview(crocodileView)
                    self.viewArray[ObjectIdentifier(crocodile)] = crocodileView
                }
            case .remove(let object):
                if let object = object as? Frog {
                    self.gameStage.getFrog().center = self.gameView.startView.center
                    self.gameView.frogView.center = self.gameStage.getFrog().center
                    return
                }
                
                self.viewArray[ObjectIdentifier(object)]?.removeFromSuperview()
                
            case .positionChanged(let object, let position):
                if let frog = object as? Frog {
                    self.gameView.frogView.center = frog.center
                } else if let object = object as? GameMovableObject {
                    // log는 GameView 좌표계 기준의 position을 갖고 있고,
                    // logView는 riverView 안에 있으니, 변환 필요
                    for (index, terrain) in self.gameStage.getTerrainArray().enumerated() {
                        guard let river = terrain as? River else { continue }
                        
                        if river.getMovableObjects().contains(where: { $0 === object }) {
                            let riverView = self.terrainViews[index]
                            let localPoint = self.gameView.convert(position, to: riverView)
                            self.viewArray[ObjectIdentifier(object)]?.center = localPoint
                            break
                        }
                    }
                }
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        gameStart()
    }
    
    override func loadView() {
        super.loadView()
        view = gameView
    }
    // 강과 육지뷰, 목표지점뷰를 랜덤하게 배치한다.
    private func setupStageViews() {
        for terrain in gameStage.getTerrainArray() {
            let terrainView: UIView
            
            if terrain is River {
                terrainView = UIView()
                terrainView.backgroundColor = .blue
                terrainView.layer.borderWidth = 1
                
                terrainViews.append(terrainView)
            } else {
                terrainView = UIView()
                terrainView.backgroundColor = .lightGray
                terrainView.layer.borderWidth = 1
                terrainViews.append(terrainView)
            }
            
            gameView.addSubview(terrainView)
        }
    }
    
    private func gameStart() {
        gameStage.gameStart(position: gameView.startView.center)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
            
        for (index, terrain) in gameStage.getTerrainArray().enumerated() {
            let terrainHeight = (view.bounds.height - 160) / CGFloat(gameStage.getTerrainArray().count)
            let terrainWidth = view.bounds.width
            let y = CGFloat(index) * terrainHeight + 80
            terrain.center = CGPoint(x: terrainWidth / 2, y: y + terrainHeight / 2)
            terrain.size = CGSize(width: terrainWidth, height: terrainHeight)
            terrainViews[index].frame = terrain.frame
        }
    }
    
    @objc func jumpButtonTapped() {
        gameStage.jumpFrog(jumpDistanceValue: (view.bounds.height - 160) / CGFloat(terrainViews.count))
    }
    
    @objc func restartButtonTapped() {
        gameStage.restart()
        gameView.restartView.isHidden = true
    }
    // 각 장애물들이 어느 지형에 있는지 탐색
    private func findLand(for snake: Snake) -> UIView? {
        for (index, terrain) in self.gameStage.getTerrainArray().enumerated() {
            guard let land = terrain as? Land else { continue }
            if land.getObjects().contains(where: { $0 === snake }) {
                return self.terrainViews[index]
            }
        }
        return nil
    }
    
    private func findRiver(for object: GameCollidableObject) -> UIView? {
        for (index, terrain) in self.gameStage.getTerrainArray().enumerated() {
            guard let river = terrain as? River else { continue }

            if river.getMovableObjects().contains(where: { $0 === object}) {
                return self.terrainViews[index]
            }
        }
        return nil
    }

}

