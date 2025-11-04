import SwiftUI

struct SpaceListView: View {
    @StateObject private var viewModel = StorageViewModel()
    @State private var showingAddSpace = false
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.95, blue: 0.9), Color(red: 0.95, green: 0.9, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if viewModel.spaces.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "archivebox")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.6, blue: 0.7), Color(red: 0.9, green: 0.4, blue: 0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Text("还没有收纳空间")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("点击右上角 + 开始创建")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(Array(viewModel.spaces.enumerated()), id: \.element.id) { index, space in
                            NavigationLink(destination: SpaceDetailView(space: space, viewModel: viewModel)) {
                                SpaceCardContentView(space: space, index: index)
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        viewModel.deleteSpace(space)
                                    }
                                } label: {
                                    Label("删除", systemImage: "trash.fill")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("我的收纳空间")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSpace = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.6, blue: 0.7), Color(red: 0.9, green: 0.4, blue: 0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
            }
            .sheet(isPresented: $showingAddSpace) {
                AddSpaceView(viewModel: viewModel)
            }
        }
    }
}

struct SpaceCardContentView: View {
    let space: StorageSpace
    let index: Int
    
    // 为不同的空间分配不同的渐变色
    private var cardGradient: LinearGradient {
        let gradients = [
            LinearGradient(colors: [Color(red: 1.0, green: 0.85, blue: 0.9), Color(red: 1.0, green: 0.7, blue: 0.8)], startPoint: .topLeading, endPoint: .bottomTrailing),
            LinearGradient(colors: [Color(red: 0.85, green: 0.9, blue: 1.0), Color(red: 0.7, green: 0.8, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing),
            LinearGradient(colors: [Color(red: 0.9, green: 1.0, blue: 0.85), Color(red: 0.75, green: 0.95, blue: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
            LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.8), Color(red: 1.0, green: 0.85, blue: 0.6)], startPoint: .topLeading, endPoint: .bottomTrailing),
            LinearGradient(colors: [Color(red: 0.95, green: 0.85, blue: 1.0), Color(red: 0.85, green: 0.7, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing),
        ]
        return gradients[index % gradients.count]
    }
    
    // 计算物品总数
    private var totalItemCount: Int {
        space.cells.reduce(0) { total, cell in
            total + cell.items.count
        }
    }
    
    // 计算格子总数
    private var totalCellCount: Int {
        if space.isCustomLayout {
            return space.cells.count
        } else {
            return space.rows * space.columns
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(space.type.gradient)
                    .frame(width: 60, height: 60)
                    .shadow(color: space.type.color.opacity(0.3), radius: 8, x: 0, y: 4)
                
                Image(systemName: space.type.icon)
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(space.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                if space.isCustomLayout {
                    HStack(spacing: 4) {
                        Image(systemName: "hand.draw")
                            .font(.caption)
                        Text("自定义布局 · \(totalCellCount) 个格子")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "square.grid.3x3")
                            .font(.caption)
                        Text("\(space.rows) x \(space.columns) 格子")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "shippingbox.fill")
                        .font(.caption)
                    Text("\(totalItemCount) 件物品")
                        .font(.caption)
                }
                .foregroundColor(space.type.color)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(cardGradient.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.white.opacity(0.8))
                )
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
}
