import SwiftUI

struct SpaceDetailView: View {
    let space: StorageSpace
    @ObservedObject var viewModel: StorageViewModel
    @State private var selectedCell: GridCell?
    @State private var showingAddItem = false
    @State private var showingLayoutEditor = false
    @State private var editableSpace: StorageSpace
    
    init(space: StorageSpace, viewModel: StorageViewModel) {
        self.space = space
        self.viewModel = viewModel
        self._editableSpace = State(initialValue: space)
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.98, blue: 0.95), Color(red: 0.98, green: 0.95, blue: 1.0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    if currentSpace.isCustomLayout {
                        CustomLayoutDisplayView(space: currentSpace, selectedCell: $selectedCell)
                            .padding()
                    } else {
                        GridView(space: currentSpace, selectedCell: $selectedCell)
                            .padding()
                    }
                    
                    if let cell = selectedCell {
                        if let currentCell = currentSpace.cells.first(where: { $0.id == cell.id }) {
                            CellDetailView(
                                cell: currentCell, 
                                space: currentSpace, 
                                viewModel: viewModel,
                                onItemDeleted: {
                                    // 删除后刷新选中的格子
                                    if let updatedCell = currentSpace.cells.first(where: { $0.id == cell.id }) {
                                        selectedCell = updatedCell
                                    }
                                }
                            )
                            .padding(.horizontal)
                        }
                    } else if currentSpace.isCustomLayout && currentSpace.cells.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "hand.draw")
                                .font(.system(size: 50))
                                .foregroundStyle(currentSpace.type.gradient)
                            Text("点击「编辑布局」开始添加格子")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white)
                                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.top)
            }
        }
        .navigationTitle(currentSpace.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if currentSpace.isCustomLayout {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { 
                        editableSpace = currentSpace
                        showingLayoutEditor = true 
                    }) {
                        Label("编辑布局", systemImage: "pencil.circle")
                            .foregroundStyle(currentSpace.type.gradient)
                    }
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddItem = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(currentSpace.type.gradient)
                }
                .disabled(selectedCell == nil)
            }
        }
        .sheet(isPresented: $showingAddItem) {
            if let cell = selectedCell {
                AddItemView(viewModel: viewModel, spaceId: currentSpace.id, cellId: cell.id)
            }
        }
        .sheet(isPresented: $showingLayoutEditor) {
            CustomLayoutEditorView(space: $editableSpace)
                .onDisappear {
                    viewModel.updateSpace(editableSpace)
                }
        }
    }
    
    // 获取最新的空间数据
    private var currentSpace: StorageSpace {
        viewModel.spaces.first(where: { $0.id == space.id }) ?? space
    }
}

struct CustomLayoutDisplayView: View {
    let space: StorageSpace
    @Binding var selectedCell: GridCell?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
                
                // 确保使用最新的格子数据
                ForEach(space.cells) { cell in
                    CustomCellView(
                        cell: cell,
                        isSelected: selectedCell?.id == cell.id,
                        spaceType: space.type
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedCell = cell
                        }
                    }
                }
            }
            .frame(height: 400)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation {
                    selectedCell = nil
                }
            }
        }
        .frame(height: 400)
    }
}

struct CustomCellView: View {
    let cell: GridCell
    let isSelected: Bool
    let spaceType: SpaceType

    var body: some View {
        ZStack {
            // 主体背景
            RoundedRectangle(cornerRadius: 16)
                .fill(cell.cellColor)
                .opacity(isSelected ? 1.0 : 0.85)
                .shadow(
                    color: isSelected
                        ? CellColorPalette.solidColors[cell.colorIndex % CellColorPalette.solidColors.count].opacity(0.6)
                        : Color.black.opacity(0.12),
                    radius: isSelected ? 12 : 6,
                    x: 0,
                    y: isSelected ? 4 : 2
                )

            // 选中时的边框效果
            if isSelected {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.white.opacity(0.8), lineWidth: 3)
            }

            VStack(spacing: 8) {
                if !cell.items.isEmpty {
                    Image(systemName: "shippingbox.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                    Text("\(cell.items.count)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                } else {
                    Image(systemName: "plus.circle.dotted")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.8))
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                }

                if !cell.label.isEmpty {
                    Text(cell.label)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 6)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                }
            }
        }
        .frame(width: cell.width, height: cell.height)
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .position(x: cell.xPosition, y: cell.yPosition)
        .id(cell.id) // 添加 id 确保正确更新
    }
}

struct GridView: View {
    let space: StorageSpace
    @Binding var selectedCell: GridCell?
    
    var body: some View {
        GeometryReader { geometry in
            let cellWidth = (geometry.size.width - CGFloat(space.columns + 1) * 8) / CGFloat(space.columns)
            
            VStack(spacing: 8) {
                ForEach(0..<space.rows, id: \.self) { row in
                    HStack(spacing: 8) {
                        ForEach(0..<space.columns, id: \.self) { col in
                            if let cell = getCell(row: row, col: col) {
                                CellView(cell: cell, isSelected: selectedCell?.id == cell.id, spaceType: space.type)
                                    .frame(width: cellWidth, height: cellWidth)
                                    .onTapGesture {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedCell = cell
                                        }
                                    }
                            }
                        }
                    }
                }
            }
        }
        .frame(height: calculateGridHeight())
    }
    
    private func getCell(row: Int, col: Int) -> GridCell? {
        space.cells.first { $0.row == row && $0.column == col }
    }
    
    private func calculateGridHeight() -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width - 48
        let cellWidth = (screenWidth - CGFloat(space.columns + 1) * 8) / CGFloat(space.columns)
        return CGFloat(space.rows) * cellWidth + CGFloat(space.rows + 1) * 8
    }
}

struct CellView: View {
    let cell: GridCell
    let isSelected: Bool
    let spaceType: SpaceType
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? spaceType.gradient : LinearGradient(colors: [.white], startPoint: .top, endPoint: .bottom))
                .shadow(color: isSelected ? spaceType.color.opacity(0.4) : Color.black.opacity(0.08), radius: isSelected ? 8 : 4, x: 0, y: 2)
            
            VStack(spacing: 6) {
                if !cell.items.isEmpty {
                    Image(systemName: "shippingbox.fill")
                        .font(.title2)
                        .foregroundStyle(
                            isSelected
                            ? LinearGradient(colors: [.white], startPoint: .top, endPoint: .bottom)
                            : spaceType.gradient
                        )
                    Text("\(cell.items.count)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(isSelected ? .white : spaceType.color)
                } else {
                    Image(systemName: "plus.circle.dotted")
                        .font(.title2)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : Color.gray.opacity(0.4))
                }
            }
        }
    }
}

struct CellDetailView: View {
    let cell: GridCell
    let space: StorageSpace
    @ObservedObject var viewModel: StorageViewModel
    let onItemDeleted: () -> Void
    
    @State private var itemToDelete: Item?
    @State private var showingDeleteAlert = false
    @State private var editingItem: Item?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "tray.full.fill")
                    .foregroundStyle(space.type.gradient)
                Text(cell.label)
                    .font(.headline)
                
                Spacer()
                
                if !cell.items.isEmpty {
                    Text("\(cell.items.count) 件")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if cell.items.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "cube")
                            .font(.largeTitle)
                            .foregroundColor(.gray.opacity(0.3))
                        Text("这个格子是空的")
                            .foregroundColor(.secondary)
                            .italic()
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
            } else {
                VStack(spacing: 12) {
                    ForEach(cell.items) { item in
                        ItemRowView(
                            item: item,
                            spaceType: space.type,
                            onEdit: {
                                editingItem = item
                            },
                            onDelete: {
                                itemToDelete = item
                                showingDeleteAlert = true
                            }
                        )
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
        )
        .alert("确认删除", isPresented: $showingDeleteAlert, presenting: itemToDelete) { item in
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                viewModel.deleteItem(item, from: cell.id, in: space.id)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    onItemDeleted()
                }
            }
        } message: { item in
            Text("确定要删除「\(item.name)」吗？")
        }
        .sheet(item: $editingItem) { item in
            EditItemView(
                viewModel: viewModel,
                spaceId: space.id,
                cellId: cell.id,
                item: item
            )
        }
    }
}

struct ItemRowView: View {
    let item: Item
    let spaceType: SpaceType
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showActions = false
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(spaceType.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: getCategoryIcon(item.category))
                    .foregroundColor(spaceType.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 6) {
                    Label("\(item.quantity)", systemImage: "number")
                    Text("•")
                    Text(item.category)
                    
                    if let expiryDate = item.expiryDate {
                        Text("•")
                        if expiryDate < Date() {
                            Label("已过期", systemImage: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                        } else if expiryDate.timeIntervalSinceNow < 7 * 24 * 3600 {
                            Label("即将过期", systemImage: "clock.badge.exclamationmark")
                                .foregroundColor(.orange)
                        }
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if showActions {
                HStack(spacing: 8) {
                    Button(action: {
                        showActions = false
                        onEdit()
                    }) {
                        Image(systemName: "pencil.circle.fill")
                            .font(.title3)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.4, green: 0.7, blue: 0.9), Color(red: 0.3, green: 0.6, blue: 0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    
                    Button(action: {
                        showActions = false
                        onDelete()
                    }) {
                        Image(systemName: "trash.circle.fill")
                            .font(.title3)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.4, blue: 0.4), Color(red: 0.9, green: 0.2, blue: 0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
                .transition(.scale.combined(with: .opacity))
            } else {
                Image(systemName: "ellipsis.circle")
                    .foregroundColor(.secondary)
                    .font(.title3)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 0.98, green: 0.98, blue: 1.0))
        )
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                showActions.toggle()
            }
        }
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
