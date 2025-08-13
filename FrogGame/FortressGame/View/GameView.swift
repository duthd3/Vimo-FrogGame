//
//  GameView.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/24.
//

import UIKit
import SnapKit
// 정적인 게임 UI(게임 레이아웃 틀) 생성 및 배치
// 동적인 UI는 뷰 컨트롤러에서 생성해서 뷰에 추가 및 배치해줌
final class GameView: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        render()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
        
    let jumpButton: UIButton = {
        let button = UIButton()
        button.setTitle("Jump", for: .normal)
        button.setTitleColor(UIColor.black, for: .normal)
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.black.cgColor
        return button
    }()
    
    let startView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.gray
        return view
    }()
    
    let goalView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.gray
        return view
    }()
    
    let frogView: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "Frog")
        return view
    }()
    
    let lifeLabel: UILabel = {
        let label = UILabel()
        label.text = "Life: 3"
        return label
    }()
    
    let stageLabel: UILabel = {
        let label = UILabel()
        label.text = "Stage: 1"
        return label
    }()
    
    let restartView: UIView = {
        let view = UIView()
        view.backgroundColor = .black.withAlphaComponent(0.3)
        view.isHidden = true
        return view
    }()
    
    let restartButton: UIButton = {
        let button = UIButton()
        button.setTitle("다시하기", for: .normal)
        return button
    }()
    
    private func render() {
        self.backgroundColor = .white
        
        addSubview(jumpButton)
        addSubview(startView)
        addSubview(goalView)
        addSubview(lifeLabel)
        addSubview(stageLabel)
        addSubview(restartView)
        restartView.addSubview(restartButton)
        
        jumpButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.width.equalTo(60)
            make.height.equalTo(40)
            make.centerX.equalToSuperview()
        }
        
        lifeLabel.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.width.equalTo(80)
            make.height.equalTo(40)
            make.leading.equalToSuperview()
        }
        
        stageLabel.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.width.equalTo(80)
            make.height.equalTo(40)
            make.trailing.equalToSuperview()
        }
        
        startView.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(40)
            make.bottom.equalTo(jumpButton.snp.top)
        }
        
        goalView.snp.makeConstraints { make in
            make.top.equalTo(self.safeAreaLayoutGuide.snp.top) // 안전영역 기준!
            make.width.equalToSuperview()
            make.height.equalTo(80)
        }
        restartView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview()
        }
        restartButton.snp.makeConstraints { make in
            make.centerX.centerY.equalToSuperview()
            make.width.height.equalTo(100)
        }
      
    }

}
