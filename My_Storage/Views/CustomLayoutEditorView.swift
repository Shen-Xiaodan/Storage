import SwiftUI

// 自定义布局创建器（用于首次创建）
struct CustomLayoutCreatorView: View {
    @Binding var space: StorageSpace
    let onSave: () -> Void
    let onCancel: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var selectedCellId: UUID?
    @State private var showingAddCell = false
    @State private var editingCell: GridCell?
    @State private var nextColorIndex = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.98, blue: 0.95), Color(red: 0.98, green: 0.95, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 顶部提示
                    VStack(spacing: 8) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(space.type.color)
                            Text("点击下方按钮添加格子，拖动调整位置")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Button(action: { 
                            showingAddCell = true 
                        }) {
                            HStack {
                                Image(systemName: "plus.square.fill")
                                Text("添加格子")
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(space.type.gradient)
                            .cornerRadius(12)
                            .shadow(color: space.type.color.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.9))
                    
                    // 画布区域
                    GeometryReader { geometry in
                        ZStack {
                            // 背景网格
                            Canvas { context, size in
                                let gridSize: CGFloat = 20
                                context.stroke(
                                    Path { path in
                                        for x in stride(from: 0, to: size.width, by: gridSize) {
                                            path.move(to: CGPoint(x: x, y: 0))
                                            path.addLine(to: CGPoint(x: x, y: size.height))
                                        }
                                        for y in stride(from: 0, to: size.height, by: gridSize) {
                                            path.move(to: CGPoint(x: 0, y: y))
                                            path.addLine(to: CGPoint(x: size.width, y: y))
                                        }
                                    },
                                    with: .color(.gray.opacity(0.1)),
                                    lineWidth: 0.5
                                )
                            }
                            
                            if space.cells.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "hand.tap")
                                        .font(.system(size: 60))
                                        .foregroundStyle(space.type.gradient)
                                    Text("点击上方按钮开始添加格子")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            // 格子
                            ForEach(space.cells.indices, id: \.self) { index in
                                DraggableResizableCell(
                                    cell: $space.cells[index],
                                    isSelected: selectedCellId == space.cells[index].id,
                                    spaceType: space.type,
                                    canvasSize: geometry.size,
                                    onTap: {
                                        selectedCellId = space.cells[index].id
                                    },
                                    onDoubleTap: {
                                        editingCell = space.cells[index]
                                    },
                                    onDelete: {
                                        deleteCell(at: index)
                                    }
                                )
                            }
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedCellId = nil
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.white)
                            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
                    )
                    .padding()
                }
            }
            .navigationTitle("设计 \(space.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                        onCancel()
                    }
                    .foregroundColor(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                        onSave()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(space.type.gradient)
                    .disabled(space.cells.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddCell) {
                QuickAddCellView(space: $space, nextColorIndex: $nextColorIndex)
            }
            .sheet(item: $editingCell) { cell in
                EditCellView(space: $space, cell: cell)
            }
        }
    }
    
    private func deleteCell(at index: Int) {
        withAnimation {
            space.cells.remove(at: index)
            selectedCellId = nil
        }
    }
}

// 快速添加格子视图
struct QuickAddCellView: View {
    @Binding var space: StorageSpace
    @Binding var nextColorIndex: Int
    @Environment(\.dismiss) var dismiss
    
    @State private var label = ""
    @State private var selectedSize: CellSize = .medium
    
    enum CellSize: String, CaseIterable {
        case small = "小"
        case medium = "中"
        case large = "大"
        case extraLarge = "特大"
        
        var dimensions: (width: CGFloat, height: CGFloat) {
            switch self {
            case .small: return (80, 80)
            case .medium: return (120, 120)
            case .large: return (160, 160)
            case .extraLarge: return (200, 200)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.99, green: 0.97, blue: 1.0)
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // 颜色预览
                    VStack(spacing: 12) {
                        Text("格子颜色")
                            .font(.headline)
                        
                        RoundedRectangle(cornerRadius: 16)
                            .fill(CellColorPalette.gradients[nextColorIndex % CellColorPalette.gradients.count])
                            .frame(height: 80)
                            .shadow(color: CellColorPalette.solidColors[nextColorIndex % CellColorPalette.solidColors.count].opacity(0.4), radius: 12, x: 0, y: 6)
                    }
                    .padding()
                    
                    Form {
                        Section {
                            TextField("格子名称（可选）", text: $label)
                        } header: {
                            Label("名称", systemImage: "tag")
                                .foregroundStyle(space.type.gradient)
                        }
                        
                        Section {
                            Picker("尺寸", selection: $selectedSize) {
                                ForEach(CellSize.allCases, id: \.self) { size in
                                    HStack {
                                        Text(size.rawValue)
                                        Spacer()
                                        Text("\(Int(size.dimensions.width)) x \(Int(size.dimensions.height))")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .tag(size)
                                }
                            }
                            .pickerStyle(.inline)
                        } header: {
                            Label("尺寸", systemImage: "ruler")
                                .foregroundStyle(space.type.gradient)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("添加格子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        addCell()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(space.type.gradient)
                }
            }
        }
    }
    
    private func addCell() {
        let dimensions = selectedSize.dimensions
        let defaultLabel = label.isEmpty ? "格子 \(space.cells.count + 1)" : label
        
        // 计算新格子的位置，避免重叠
        let (newX, newY) = calculateNewCellPosition(width: dimensions.width, height: dimensions.height)
        
        let newCell = GridCell(
            row: 0,
            column: 0,
            label: defaultLabel,
            xPosition: newX,
            yPosition: newY,
            width: dimensions.width,
            height: dimensions.height,
            isCustomPosition: true,
            colorIndex: nextColorIndex
        )
        
        space.cells.append(newCell)
        nextColorIndex += 1
        dismiss()
    }
    
    // 计算新格子的位置，使其不与现有格子重叠
    private func calculateNewCellPosition(width: CGFloat, height: CGFloat) -> (CGFloat, CGFloat) {
        let canvasWidth: CGFloat = 350 // 画布宽度（根据实际调整）
        let canvasHeight: CGFloat = 500 // 画布高度
        let margin: CGFloat = 20
        
        // 如果没有格子，返回中心位置
        if space.cells.isEmpty {
            return (canvasWidth / 2, canvasHeight / 2)
        }
        
        // 尝试在网格位置放置新格子
        let columns = 3
        let rows = 4
        let cellSpacingX = (canvasWidth - margin * 2) / CGFloat(columns)
        let cellSpacingY = (canvasHeight - margin * 2) / CGFloat(rows)
        
        for row in 0..<rows {
            for col in 0..<columns {
                let testX = margin + cellSpacingX * CGFloat(col) + cellSpacingX / 2
                let testY = margin + cellSpacingY * CGFloat(row) + cellSpacingY / 2
                
                // 检查这个位置是否与现有格子重叠
                var overlaps = false
                for existingCell in space.cells {
                    let dx = abs(testX - existingCell.xPosition)
                    let dy = abs(testY - existingCell.yPosition)
                    let minDistance = (width + existingCell.width) / 2 + 10
                    
                    if dx < minDistance && dy < minDistance {
                        overlaps = true
                        break
                    }
                }
                
                if !overlaps {
                    return (testX, testY)
                }
            }
        }
        
        // 如果所有网格位置都被占用，在最后一个格子旁边放置
        let lastCell = space.cells.last!
        let offsetX = lastCell.xPosition + lastCell.width / 2 + width / 2 + 20
        let offsetY = lastCell.yPosition
        
        // 确保不超出边界
        let finalX = min(offsetX, canvasWidth - width / 2 - margin)
        let finalY = min(max(offsetY, height / 2 + margin), canvasHeight - height / 2 - margin)
        
        return (finalX, finalY)
    }
}

// 现有的编辑器（用于编辑已存在的空间）
struct CustomLayoutEditorView: View {
    @Binding var space: StorageSpace
    @Environment(\.dismiss) var dismiss
    @State private var selectedCellId: UUID?
    @State private var showingAddCell = false
    @State private var editingCell: GridCell?
    @State private var nextColorIndex: Int
    
    init(space: Binding<StorageSpace>) {
        self._space = space
        self._nextColorIndex = State(initialValue: space.wrappedValue.cells.count)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.98, blue: 0.95), Color(red: 0.98, green: 0.95, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack {
                    // 工具栏
                    HStack {
                        Text("拖动格子调整位置")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Button(action: { showingAddCell = true }) {
                            Label("添加格子", systemImage: "plus.square.fill")
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(space.type.gradient)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                    }
                    .padding()
                    
                    // 画布区域
                    GeometryReader { geometry in
                        ZStack {
                            // 背景网格
                            Canvas { context, size in
                                let gridSize: CGFloat = 20
                                context.stroke(
                                    Path { path in
                                        for x in stride(from: 0, to: size.width, by: gridSize) {
                                            path.move(to: CGPoint(x: x, y: 0))
                                            path.addLine(to: CGPoint(x: x, y: size.height))
                                        }
                                        for y in stride(from: 0, to: size.height, by: gridSize) {
                                            path.move(to: CGPoint(x: 0, y: y))
                                            path.addLine(to: CGPoint(x: size.width, y: y))
                                        }
                                    },
                                    with: .color(.gray.opacity(0.1)),
                                    lineWidth: 0.5
                                )
                            }
                            
                            // 格子
                            ForEach(space.cells.indices, id: \.self) { index in
                                DraggableResizableCell(
                                    cell: $space.cells[index],
                                    isSelected: selectedCellId == space.cells[index].id,
                                    spaceType: space.type,
                                    canvasSize: geometry.size,
                                    onTap: {
                                        selectedCellId = space.cells[index].id
                                    },
                                    onDoubleTap: {
                                        editingCell = space.cells[index]
                                    },
                                    onDelete: {
                                        deleteCell(at: index)
                                    }
                                )
                            }
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedCellId = nil
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.white)
                            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
                    )
                    .padding()
                }
            }
            .navigationTitle("编辑布局")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(space.type.gradient)
                }
            }
            .sheet(isPresented: $showingAddCell) {
                QuickAddCellView(space: $space, nextColorIndex: $nextColorIndex)
            }
            .sheet(item: $editingCell) { cell in
                EditCellView(space: $space, cell: cell)
            }
        }
    }
    
    private func deleteCell(at index: Int) {
        withAnimation {
            space.cells.remove(at: index)
            selectedCellId = nil
        }
    }
}

struct DraggableResizableCell: View {
    @Binding var cell: GridCell
    let isSelected: Bool
    let spaceType: SpaceType
    let canvasSize: CGSize
    let onTap: () -> Void
    let onDoubleTap: () -> Void
    let onDelete: () -> Void
    
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(cell.cellColor)
                .opacity(isSelected ? 1.0 : 0.8)
                .shadow(
                    color: isSelected 
                        ? CellColorPalette.solidColors[cell.colorIndex % CellColorPalette.solidColors.count].opacity(0.5) 
                        : Color.black.opacity(0.08), 
                    radius: isSelected ? 12 : 4, 
                    x: 0, 
                    y: 2
                )
            
            VStack(spacing: 6) {
                if !cell.items.isEmpty {
                    Image(systemName: "shippingbox.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                    Text("\(cell.items.count)")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "cube")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                if !cell.label.isEmpty {
                    Text(cell.label)
                        .font(.caption2)
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .padding(.horizontal, 4)
                }
            }
            
            // 删除按钮（仅选中时显示）
            if isSelected {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: onDelete) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color(red: 1.0, green: 0.4, blue: 0.4), Color(red: 0.9, green: 0.2, blue: 0.3)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .background(
                                    Circle()
                                        .fill(.white)
                                        .frame(width: 24, height: 24)
                                )
                        }
                        .padding(4)
                    }
                    Spacer()
                }
            }
        }
        .frame(width: cell.width, height: cell.height)
        .scaleEffect(isDragging ? 1.05 : 1.0)
        .position(
            x: isDragging ? cell.xPosition + dragOffset.width : cell.xPosition,
            y: isDragging ? cell.yPosition + dragOffset.height : cell.yPosition
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
        .gesture(
            DragGesture(minimumDistance: 5)
                .onChanged { value in
                    if !isDragging {
                        isDragging = true
                    }
                    dragOffset = value.translation
                }
                .onEnded { value in
                    let newX = cell.xPosition + value.translation.width
                    let newY = cell.yPosition + value.translation.height
                    
                    // 边界限制
                    let halfWidth = cell.width / 2
                    let halfHeight = cell.height / 2
                    
                    let constrainedX = max(halfWidth + 10, min(canvasSize.width - halfWidth - 10, newX))
                    let constrainedY = max(halfHeight + 10, min(canvasSize.height - halfHeight - 10, newY))
                    
                    // 立即更新位置，不使用动画
                    cell.xPosition = constrainedX
                    cell.yPosition = constrainedY
                    cell.isCustomPosition = true
                    
                    // 重置状态
                    dragOffset = .zero
                    isDragging = false
                }
        )
        .onTapGesture {
            if !isDragging {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                    onTap()
                }
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            if !isDragging {
                onDoubleTap()
            }
        }
    }
}

// 现有的编辑格子视图
struct EditCellView: View {
    @Binding var space: StorageSpace
    let cell: GridCell
    @Environment(\.dismiss) var dismiss
    
    @State private var label = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.99, green: 0.97, blue: 1.0)
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        TextField("格子名称", text: $label)
                    } header: {
                        Label("编辑名称", systemImage: "tag")
                            .foregroundStyle(space.type.gradient)
                    }
                    
                    Section {
                        VStack(spacing: 12) {
                            Text("当前颜色")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            RoundedRectangle(cornerRadius: 12)
                                .fill(cell.cellColor)
                                .frame(height: 60)
                                .shadow(radius: 4)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("编辑格子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(space.type.gradient)
                }
            }
            .onAppear {
                label = cell.label
            }
        }
    }
    
    private func saveChanges() {
        if let index = space.cells.firstIndex(where: { $0.id == cell.id }) {
            space.cells[index].label = label
        }
        dismiss()
    }
}
