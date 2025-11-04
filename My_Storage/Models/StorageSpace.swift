import Foundation
import SwiftUI

enum SpaceType: String, Codable, CaseIterable {
    case refrigerator = "冰箱"
    case wardrobe = "衣柜"
    case cabinet = "橱柜"
    case drawer = "抽屉"
    case custom = "自定义"
    
    var icon: String {
        switch self {
        case .refrigerator: return "refrigerator"
        case .wardrobe: return "tshirt"
        case .cabinet: return "cabinet"
        case .drawer: return "square.stack.3d.up"
        case .custom: return "square.grid.2x2"
        }
    }
    
    var color: Color {
        switch self {
        case .refrigerator: return Color(red: 0.4, green: 0.7, blue: 0.9)
        case .wardrobe: return Color(red: 0.8, green: 0.6, blue: 0.9)
        case .cabinet: return Color(red: 1.0, green: 0.75, blue: 0.5)
        case .drawer: return Color(red: 0.6, green: 0.85, blue: 0.7)
        case .custom: return Color(red: 0.95, green: 0.7, blue: 0.8)
        }
    }
    
    var gradient: LinearGradient {
        switch self {
        case .refrigerator:
            return LinearGradient(colors: [Color(red: 0.5, green: 0.8, blue: 1.0), Color(red: 0.3, green: 0.6, blue: 0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .wardrobe:
            return LinearGradient(colors: [Color(red: 0.9, green: 0.7, blue: 1.0), Color(red: 0.7, green: 0.5, blue: 0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .cabinet:
            return LinearGradient(colors: [Color(red: 1.0, green: 0.85, blue: 0.6), Color(red: 0.9, green: 0.65, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .drawer:
            return LinearGradient(colors: [Color(red: 0.7, green: 0.95, blue: 0.8), Color(red: 0.5, green: 0.75, blue: 0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .custom:
            return LinearGradient(colors: [Color(red: 1.0, green: 0.8, blue: 0.9), Color(red: 0.9, green: 0.6, blue: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

struct GridCell: Identifiable, Codable, Equatable {
    var id = UUID()
    var row: Int
    var column: Int
    var items: [Item]
    var label: String
    
    // 自定义布局属性
    var xPosition: CGFloat
    var yPosition: CGFloat
    var width: CGFloat
    var height: CGFloat
    var isCustomPosition: Bool
    
    // 颜色属性
    var colorIndex: Int
    
    init(row: Int, column: Int, label: String = "", xPosition: CGFloat = 0, yPosition: CGFloat = 0, width: CGFloat = 100, height: CGFloat = 100, isCustomPosition: Bool = false, colorIndex: Int = 0) {
        self.row = row
        self.column = column
        self.items = []
        self.label = label
        self.xPosition = xPosition
        self.yPosition = yPosition
        self.width = width
        self.height = height
        self.isCustomPosition = isCustomPosition
        self.colorIndex = colorIndex
    }
    
    var cellColor: LinearGradient {
        CellColorPalette.gradients[colorIndex % CellColorPalette.gradients.count]
    }
    
    static func == (lhs: GridCell, rhs: GridCell) -> Bool {
        lhs.id == rhs.id
    }
}

// 格子颜色调色板
struct CellColorPalette {
    static let gradients: [LinearGradient] = [
        // 柔和粉红
        LinearGradient(colors: [Color(red: 1.0, green: 0.85, blue: 0.9), Color(red: 1.0, green: 0.7, blue: 0.8)], startPoint: .topLeading, endPoint: .bottomTrailing),
        // 温暖橙色
        LinearGradient(colors: [Color(red: 1.0, green: 0.9, blue: 0.7), Color(red: 1.0, green: 0.75, blue: 0.5)], startPoint: .topLeading, endPoint: .bottomTrailing),
        // 清新绿色
        LinearGradient(colors: [Color(red: 0.8, green: 0.95, blue: 0.85), Color(red: 0.6, green: 0.85, blue: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
        // 天空蓝
        LinearGradient(colors: [Color(red: 0.7, green: 0.9, blue: 1.0), Color(red: 0.5, green: 0.75, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing),
        // 薰衣草紫
        LinearGradient(colors: [Color(red: 0.9, green: 0.8, blue: 1.0), Color(red: 0.75, green: 0.65, blue: 0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
    ]
    
    static let solidColors: [Color] = [
        Color(red: 1.0, green: 0.8, blue: 0.85),
        Color(red: 1.0, green: 0.85, blue: 0.6),
        Color(red: 0.7, green: 0.9, blue: 0.8),
        Color(red: 0.6, green: 0.85, blue: 1.0),
        Color(red: 0.85, green: 0.75, blue: 0.95),
        Color(red: 1.0, green: 0.95, blue: 0.7),
        Color(red: 0.6, green: 0.95, blue: 0.85),
        Color(red: 1.0, green: 0.75, blue: 0.65),
        Color(red: 0.8, green: 0.8, blue: 0.9),
        Color(red: 1.0, green: 0.85, blue: 0.8),
    ]
}

struct StorageSpace: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var type: SpaceType
    var rows: Int
    var columns: Int
    var cells: [GridCell]
    var createdDate: Date
    var isCustomLayout: Bool
    
    init(name: String, type: SpaceType, rows: Int = 3, columns: Int = 3, isCustomLayout: Bool = false) {
        self.name = name
        self.type = type
        self.rows = rows
        self.columns = columns
        self.createdDate = Date()
        self.isCustomLayout = isCustomLayout
        
        var cells: [GridCell] = []
        
        if isCustomLayout {
            // 自定义布局：创建空白画布，用户可以添加格子
            cells = []
        } else {
            // 网格布局：创建规则排列的格子
            for row in 0..<rows {
                for col in 0..<columns {
                    cells.append(GridCell(row: row, column: col, label: "格子 \(row)-\(col)"))
                }
            }
        }
        self.cells = cells
    }
    
    static func == (lhs: StorageSpace, rhs: StorageSpace) -> Bool {
        lhs.id == rhs.id
    }
}
