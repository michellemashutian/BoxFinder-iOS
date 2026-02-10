import SwiftUI
import CoreData

struct ItemPhotosGridView: View {
    @Environment(\.managedObjectContext) private var moc
    let container: Container
    @State private var showAddItem = false
    @State private var refreshID = UUID()
    @State private var refreshCounter = 0
    
    var itemsArray: [ItemPhoto] {
        let items = (container.items?.allObjects as? [ItemPhoto])?.sorted { ($0.createdAt ?? Date()) > ($1.createdAt ?? Date()) } ?? []
        _ = refreshCounter // Access to trigger recompute
        return items
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Items in Box")
                    .font(.headline)
                Spacer()
                Button(action: { showAddItem = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                }
            }
            
            if itemsArray.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No items yet")
                        .foregroundColor(.secondary)
                    Text("Tap + to add photos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(itemsArray, id: \.id) { item in
                            ItemPhotoCard(item: item, onDelete: {
                                deleteItem(item)
                            }, onEditComplete: {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    moc.refresh(container, mergeChanges: true)
                                    refreshID = UUID()
                                    refreshCounter += 1
                                }
                            })
                        }
                    }
                }
                .id(refreshID)
            }
        }
        .sheet(isPresented: $showAddItem) {
            AddItemView(container: container)
                .onDisappear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        moc.refresh(container, mergeChanges: true)
                        refreshID = UUID()
                        refreshCounter += 1
                    }
                }
        }
    }
    
    private func deleteItem(_ item: ItemPhoto) {
        if let path = item.imagePath {
            PhotoStore.shared.deletePhoto(path: path)
        }
        container.removeFromItems(item)
        moc.delete(item)
        do {
            try moc.save()
        } catch {
            print("Error deleting item: \(error)")
        }
    }
}

struct ItemPhotoCard: View {
    let item: ItemPhoto
    let onDelete: () -> Void
    let onEditComplete: (() -> Void)?
    @State private var showEditMenu = false
    @State private var showEditSheet = false
    @Environment(\.managedObjectContext) private var moc
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Photo - Fixed size
            if let imagePath = item.imagePath, let image = PhotoStore.shared.loadPhoto(path: imagePath) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 130, height: 130)
                    .clipped()
                    .cornerRadius(10)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 130, height: 130)
                    .cornerRadius(10)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            
            // Tags - Consistent height
            VStack(alignment: .leading, spacing: 4) {
                if let tags = item.tags, !tags.isEmpty {
                    ForEach(tags.prefix(2), id: \.self) { tag in
                        HStack(spacing: 4) {
                            Image(systemName: "tag.fill")
                                .font(.caption2)
                            Text(tag)
                                .font(.caption2)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.blue.opacity(0.15))
                        .cornerRadius(4)
                    }
                    
                    if tags.count > 2 {
                        Text("+\(tags.count - 2) more tag(s)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.top, 2)
                    }
                } else {
                    Text("No tags")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .italic()
                }
            }
            .frame(height: 50, alignment: .topLeading)
            
            // Buttons - Fixed size
            HStack(spacing: 6) {
                Button {
                    showEditSheet = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                        .font(.caption2)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
                
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Delete", systemImage: "trash")
                        .font(.caption2)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .frame(width: 130)
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .sheet(isPresented: $showEditSheet) {
            EditItemView(item: item)
                .onDisappear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        moc.refresh(item, mergeChanges: true)
                        onEditComplete?()
                    }
                }
        }
    }
}

#Preview {
    ItemPhotosGridView(container: Container(context: CoreDataStack.shared.viewContext))
        .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
}
