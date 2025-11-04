import SwiftUI

struct EditItemView: View {
    @ObservedObject var viewModel: StorageViewModel
    let spaceId: UUID
    let cellId: UUID
    @State private var item: Item
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String
    @State private var quantity: Int
    @State private var category: String
    @State private var purchaseDate: Date
    @State private var hasExpiryDate: Bool
    @State private var expiryDate: Date
    @State private var note: String
    
    let categories = ["食品", "衣物", "日用品", "药品", "工具", "其他"]
    
    init(viewModel: StorageViewModel, spaceId: UUID, cellId: UUID, item: Item) {
        self.viewModel = viewModel
        self.spaceId = spaceId
        self.cellId = cellId
        self._item = State(initialValue: item)
        
        // 初始化所有状态
        self._name = State(initialValue: item.name)
        self._quantity = State(initialValue: item.quantity)
        self._category = State(initialValue: item.category)
        self._purchaseDate = State(initialValue: item.purchaseDate)
        self._hasExpiryDate = State(initialValue: item.expiryDate != nil)
        self._expiryDate = State(initialValue: item.expiryDate ?? Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date())
        self._note = State(initialValue: item.note)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.99, green: 0.97, blue: 1.0)
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        TextField("物品名称", text: $name)
                        
                        Stepper("数量: \(quantity)", value: $quantity, in: 1...999)
                        
                        Picker("分类", selection: $category) {
                            ForEach(categories, id: \.self) { cat in
                                HStack {
                                    Image(systemName: getCategoryIcon(cat))
                                    Text(cat)
                                }
                                .tag(cat)
                            }
                        }
                    } header: {
                        Label("物品信息", systemImage: "tag")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.6, blue: 0.7), Color(red: 0.9, green: 0.4, blue: 0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    
                    Section {
                        DatePicker("购买日期", selection: $purchaseDate, displayedComponents: .date)
                        
                        Toggle("设置过期日期", isOn: $hasExpiryDate)
                        
                        if hasExpiryDate {
                            DatePicker("过期日期", selection: $expiryDate, displayedComponents: .date)
                        }
                    } header: {
                        Label("日期", systemImage: "calendar")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.4, green: 0.7, blue: 0.9), Color(red: 0.3, green: 0.6, blue: 0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    
                    Section {
                        TextEditor(text: $note)
                            .frame(height: 100)
                    } header: {
                        Label("备注", systemImage: "note.text")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.6, green: 0.85, blue: 0.7), Color(red: 0.5, green: 0.75, blue: 0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("编辑物品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveItem()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.6, blue: 0.7), Color(red: 0.9, green: 0.4, blue: 0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveItem() {
        item.name = name
        item.quantity = quantity
        item.category = category
        item.purchaseDate = purchaseDate
        item.expiryDate = hasExpiryDate ? expiryDate : nil
        item.note = note
        
        viewModel.updateItem(item, in: cellId, in: spaceId)
        dismiss()
    }
    
    private func getCategoryIcon(_ category: String) -> String {
        switch category {
        case "食品": return "fork.knife"
        case "衣物": return "tshirt"
        case "日用品": return "lightbulb"
        case "药品": return "cross.case"
        case "工具": return "hammer"
        default: return "shippingbox"
        }
    }
}
