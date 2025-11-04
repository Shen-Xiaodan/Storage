import SwiftUI

struct AddSpaceView: View {
    @ObservedObject var viewModel: StorageViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var selectedType: SpaceType = .refrigerator
    @State private var rows = 3
    @State private var columns = 3
    @State private var isCustomLayout = false
    @State private var showingLayoutEditor = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.99, green: 0.97, blue: 1.0)
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        TextField("空间名称", text: $name)
                            .font(.body)
                        
                        Picker("空间类型", selection: $selectedType) {
                            ForEach(SpaceType.allCases, id: \.self) { type in
                                HStack {
                                    Image(systemName: type.icon)
                                        .foregroundColor(type.color)
                                    Text(type.rawValue)
                                }
                                .tag(type)
                            }
                        }
                    } header: {
                        Label("基本信息", systemImage: "info.circle")
                            .foregroundStyle(selectedType.gradient)
                    }
                    
                    Section {
                        Toggle(isOn: $isCustomLayout) {
                            HStack {
                                Image(systemName: isCustomLayout ? "hand.draw" : "square.grid.3x3")
                                    .foregroundColor(selectedType.color)
                                Text(isCustomLayout ? "自定义布局" : "网格布局")
                            }
                        }
                        .tint(selectedType.color)
                        
                        if isCustomLayout {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("您可以自由拖动和调整每个格子的位置与大小")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Button(action: {
                                    if !name.isEmpty {
                                        showingLayoutEditor = true
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "pencil.and.scribble")
                                        Text("开始设计布局")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(selectedType.color)
                                .disabled(name.isEmpty)
                            }
                            .padding(.vertical, 4)
                        }
                    } header: {
                        Label("布局方式", systemImage: "square.on.square")
                            .foregroundStyle(selectedType.gradient)
                    }
                    
                    if !isCustomLayout {
                        Section {
                            Stepper("行数: \(rows)", value: $rows, in: 1...10)
                            Stepper("列数: \(columns)", value: $columns, in: 1...10)
                            
                            HStack {
                                Spacer()
                                Text("共 \(rows * columns) 个格子")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                        } header: {
                            Label("格子布局", systemImage: "square.grid.3x3")
                                .foregroundStyle(selectedType.gradient)
                        }
                        
                        Section {
                            GridPreview(rows: rows, columns: columns, spaceType: selectedType)
                                .frame(height: 200)
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                        } header: {
                            Label("预览", systemImage: "eye")
                                .foregroundStyle(selectedType.gradient)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("新建空间")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !isCustomLayout {
                        Button("保存") {
                            saveSpace()
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(selectedType.gradient)
                        .disabled(name.isEmpty)
                    }
                }
            }
            .fullScreenCover(isPresented: $showingLayoutEditor) {
                CustomLayoutCreatorWrapper(
                    spaceName: name,
                    spaceType: selectedType,
                    viewModel: viewModel,
                    onDismiss: { dismiss() }
                )
            }
        }
    }
    
    private func saveSpace() {
        let space = StorageSpace(
            name: name,
            type: selectedType,
            rows: rows,
            columns: columns,
            isCustomLayout: false
        )
        viewModel.addSpace(space)
        dismiss()
    }
}

// 包装器视图，用于创建自定义布局
struct CustomLayoutCreatorWrapper: View {
    let spaceName: String
    let spaceType: SpaceType
    @ObservedObject var viewModel: StorageViewModel
    let onDismiss: () -> Void
    
    @State private var space: StorageSpace
    
    init(spaceName: String, spaceType: SpaceType, viewModel: StorageViewModel, onDismiss: @escaping () -> Void) {
        self.spaceName = spaceName
        self.spaceType = spaceType
        self.viewModel = viewModel
        self.onDismiss = onDismiss
        
        // 立即初始化空间
        self._space = State(initialValue: StorageSpace(
            name: spaceName,
            type: spaceType,
            rows: 0,
            columns: 0,
            isCustomLayout: true
        ))
    }
    
    var body: some View {
        CustomLayoutCreatorView(
            space: $space,
            onSave: {
                viewModel.addSpace(space)
                onDismiss()
            },
            onCancel: {
                // 取消时不保存
            }
        )
    }
}

struct GridPreview: View {
    let rows: Int
    let columns: Int
    let spaceType: SpaceType
    
    var body: some View {
        GeometryReader { geometry in
            let cellWidth = (geometry.size.width - CGFloat(columns + 1) * 8) / CGFloat(columns)
            let cellHeight = (geometry.size.height - CGFloat(rows + 1) * 8) / CGFloat(rows)
            
            VStack(spacing: 8) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 8) {
                        ForEach(0..<columns, id: \.self) { col in
                            RoundedRectangle(cornerRadius: 8)
                                .fill(spaceType.color.opacity(0.2))
                                .frame(width: cellWidth, height: cellHeight)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(spaceType.color.opacity(0.4), lineWidth: 1)
                                )
                        }
                    }
                }
            }
            .padding(8)
        }
    }
}
