//
//  Item.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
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
