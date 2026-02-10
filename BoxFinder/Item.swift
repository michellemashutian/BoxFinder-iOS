//
//  Item.swift
//  BoxFinder
//
//  Created by shutianma on 2026/2/9.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
