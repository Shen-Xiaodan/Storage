import Foundation
import SwiftUI
import Combine

class StorageViewModel: ObservableObject {
    @Published var spaces: [StorageSpace]
    
    private let savePath = FileManager.documentDirectory.appendingPathComponent("spaces.json")
    
    init() {
        self.spaces = []
        loadSpaces()
    }
    
    func addSpace(_ space: StorageSpace) {
        spaces.append(space)
        saveSpaces()
    }
    
    func updateSpace(_ space: StorageSpace) {
        if let index = spaces.firstIndex(where: { $0.id == space.id }) {
            spaces[index] = space
            saveSpaces()
        }
    }
    
    func deleteSpace(_ space: StorageSpace) {
        spaces.removeAll { $0.id == space.id }
        saveSpaces()
    }
    
    func addItem(_ item: Item, to cellId: UUID, in spaceId: UUID) {
        guard let spaceIndex = spaces.firstIndex(where: { $0.id == spaceId }),
              let cellIndex = spaces[spaceIndex].cells.firstIndex(where: { $0.id == cellId }) else {
            return
        }
        spaces[spaceIndex].cells[cellIndex].items.append(item)
        saveSpaces()
    }
    
    func deleteItem(_ item: Item, from cellId: UUID, in spaceId: UUID) {
        guard let spaceIndex = spaces.firstIndex(where: { $0.id == spaceId }),
              let cellIndex = spaces[spaceIndex].cells.firstIndex(where: { $0.id == cellId }) else {
            return
        }
        spaces[spaceIndex].cells[cellIndex].items.removeAll { $0.id == item.id }
        saveSpaces()
    }
    
    func updateItem(_ item: Item, in cellId: UUID, in spaceId: UUID) {
        guard let spaceIndex = spaces.firstIndex(where: { $0.id == spaceId }),
              let cellIndex = spaces[spaceIndex].cells.firstIndex(where: { $0.id == cellId }),
              let itemIndex = spaces[spaceIndex].cells[cellIndex].items.firstIndex(where: { $0.id == item.id }) else {
            return
        }
        spaces[spaceIndex].cells[cellIndex].items[itemIndex] = item
        saveSpaces()
    }
    
    private func saveSpaces() {
        do {
            let data = try JSONEncoder().encode(spaces)
            try data.write(to: savePath)
            // 确保触发 UI 更新
            DispatchQueue.main.async { [weak self] in
                self?.objectWillChange.send()
            }
        } catch {
            print("保存失败: \(error.localizedDescription)")
        }
    }
    
    private func loadSpaces() {
        do {
            let data = try Data(contentsOf: savePath)
            spaces = try JSONDecoder().decode([StorageSpace].self, from: data)
        } catch {
            spaces = []
        }
    }
}

extension FileManager {
    static var documentDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
