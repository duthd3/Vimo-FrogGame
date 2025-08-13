//
//  Log.swift
//  FortressGame
//
//  Created by 비모소프트 on 2025/06/26.
//

import Foundation
import UIKit

final class Log: GameMovableObject {
    init(center: CGPoint, velocity: CGFloat) {
          super.init(center: center, size: CGSize(width: 120, height: 40), velocity: velocity)
    }
}
