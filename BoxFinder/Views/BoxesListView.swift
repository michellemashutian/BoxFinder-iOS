import SwiftUI
import CoreData

struct BoxesListView: View {
    @Environment(\.managedObjectContext) private var moc
    @FetchRequest(
        entity: Container.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Container.createdAt, ascending: false)]
    ) var containers: FetchedResults<Container>
    @State private var showingCreateBox = false
    @State private var newBoxName = ""
    @State private var newLocationName = ""
    
    var existingLocations: [String] {
        var locations = Set<String>()
        for container in containers {
            if let location = container.locationName, !location.isEmpty {
                locations.insert(location)
            }
        }
        return locations.sorted()
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(.systemBackground),
                        Color(.systemGray6)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if containers.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "archivebox")
                            .font(.system(size: 60))
                            .foregroundColor(.blue.opacity(0.6))
                        
                        VStack(spacing: 8) {
                            Text("No Boxes Yet")
                                .font(.system(size: 22, weight: .bold))
                            Text("Create your first box to organize your items")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Button(action: { showingCreateBox = true }) {
                            Label("Create Box", systemImage: "plus.circle.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 10)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .padding(40)
                } else {
                    List {
                        ForEach(containers) { container in
                            NavigationLink(destination: ContainerDetailView(container: container)) {
                                let itemsCount = (container.items?.count) ?? 0
                                let tagsSet = Set((container.items?.allObjects as? [ItemPhoto] ?? []).flatMap { $0.tags ?? [] })
                                
                                HStack(spacing: 14) {
                                    if let path = container.boxPhotoPath, let image = PhotoStore.shared.loadPhoto(path: path) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 70, height: 70)
                                            .clipped()
                                            .cornerRadius(12)
                                            .shadow(color: Color.black.opacity(0.1), radius: 4)
                                    } else {
                                        Image(systemName: "photo.fill")
                                            .font(.system(size: 32))
                                            .frame(width: 70, height: 70)
                                            .background(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color.blue.opacity(0.2),
                                                        Color.blue.opacity(0.1)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .cornerRadius(12)
                                            .foregroundColor(.blue)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(container.name ?? "Unnamed")
                                            .font(.system(size: 17, weight: .semibold))
                                        if let location = container.locationName, !location.isEmpty {
                                            HStack(spacing: 4) {
                                                Image(systemName: "location.fill")
                                                    .font(.caption2)
                                                    .foregroundColor(.orange)
                                                Text(location)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                        HStack(spacing: 14) {
                                            Label("\(itemsCount)", systemImage: "photo.stack.fill")
                                                .font(.caption)
                                                .foregroundColor(.blue)
                                            if itemsCount > 0 {
                                                Label("\(tagsSet.count)", systemImage: "tag.fill")
                                                    .font(.caption)
                                                    .foregroundColor(.orange)
                                            }
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: deleteContainers)
                    }
                    .listStyle(.insetGrouped)
                    
                }
            }
            .navigationTitle("📦 Boxes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateBox = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 18))
                    }
                }
            }
            .sheet(isPresented: $showingCreateBox) {
                NavigationStack {
                    VStack(spacing: 0) {
                        Form {
                            Section("Box Name") {
                                TextField("e.g., Kitchen Cables", text: $newBoxName)
                            }
                            Section("Location") {
                                TextField("e.g., Garage, Attic, Basement", text: $newLocationName)
                                if !existingLocations.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Existing Locations")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .fontWeight(.medium)
                                        FlexibleList(items: existingLocations) { location in
                                            Button(action: { newLocationName = location }) {
                                                Text(location)
                                                    .font(.caption)
                                                    .padding(.horizontal, 10)
                                                    .padding(.vertical, 6)
                                                    .background(Color.blue.opacity(0.1))
                                                    .cornerRadius(8)
                                                    .foregroundColor(.blue)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        Spacer()
                    }
                    .navigationTitle("Create New Box")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Cancel") { showingCreateBox = false }
                        }
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Create") {
                                guard !newBoxName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                                let newContainer = Container(context: moc)
                                newContainer.name = newBoxName
                                newContainer.locationName = newLocationName.isEmpty ? nil : newLocationName
                                newContainer.id = UUID().uuidString
                                newContainer.createdAt = Date()
                                moc.insert(newContainer)
                                do {
                                    try moc.save()
                                } catch {
                                    print("Error saving container: \(error)")
                                }
                                newBoxName = ""
                                newLocationName = ""
                                showingCreateBox = false
                            }
                            .disabled(newBoxName.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
    
    private func deleteContainers(offsets: IndexSet) {
        for index in offsets {
            let container = containers[index]
            if let items = container.items?.allObjects as? [ItemPhoto] {
                for item in items {
                    if let path = item.imagePath { PhotoStore.shared.deletePhoto(path: path) }
                }
            }
            if let path = container.boxPhotoPath {
                PhotoStore.shared.deletePhoto(path: path)
            }
            if let path = container.locationPhotoPath {
                PhotoStore.shared.deletePhoto(path: path)
            }
            moc.delete(container)
        }
        
        do {
            try moc.save()
        } catch {
            print("Error deleting container: \(error)")
        }
    }
}

struct PhotoCard: View {
    let label: String
    let image: UIImage?
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .fontWeight(.medium)
            
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 140)
                    .clipped()
                    .cornerRadius(12)
                    .onTapGesture { onTap() }
            } else {
                Button(action: onTap) {
                    VStack(spacing: 8) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 24))
                        Text("Add Photo")
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 140)
                    .foregroundColor(.blue)
                    .background(Color.blue.opacity(0.05))
                    .cornerRadius(12)
                }
            }
        }
    }
}

struct StatCard: View {
    let label: String
    let value: String
    var onTap: (() -> Void)? = nil
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(.systemGray6),
                            Color(.systemGray5)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = false
                }
                onTap?()
            }
        }
    }
}

struct ContainerDetailView: View {
    let container: Container
    @Environment(\.managedObjectContext) private var moc
    @Environment(\.dismiss) var dismiss
    @State private var showingBoxPhotoEditor = false
    @State private var showingLocationPhotoEditor = false
    @State private var showDeleteConfirmation = false
    @State private var refreshTrigger = UUID()
    @State private var showItemsDetail = false
    @State private var showTagsDetail = false
    @State private var showingEditLocation = false
    @State private var editedLocationName = ""
    
    var itemsArray: [ItemPhoto] {
        (container.items?.allObjects as? [ItemPhoto]) ?? []
    }
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(container.name ?? "Unnamed")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        if let location = container.locationName, !location.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "location.fill")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                                Text(location)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button(action: {
                                    editedLocationName = container.locationName ?? ""
                                    showingEditLocation = true
                                }) {
                                    Image(systemName: "pencil.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        } else {
                            Button(action: {
                                editedLocationName = ""
                                showingEditLocation = true
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "location.plus")
                                        .font(.caption)
                                    Text("Add Location")
                                        .font(.subheadline)
                                }
                                .foregroundColor(.orange)
                            }
                        }
                        Text("Created: \(container.createdAt?.formatted(date: .abbreviated, time: .omitted) ?? "")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Photos")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        HStack(spacing: 12) {
                            PhotoCard(
                                label: "Box Photo",
                                image: container.boxPhotoPath.flatMap { PhotoStore.shared.loadPhoto(path: $0) },
                                onTap: { showingBoxPhotoEditor = true }
                            )
                            
                            PhotoCard(
                                label: "Location",
                                image: container.locationPhotoPath.flatMap { PhotoStore.shared.loadPhoto(path: $0) },
                                onTap: { showingLocationPhotoEditor = true }
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    Divider()
                        .padding(.horizontal)
                    
                    ItemPhotosGridView(container: container)
                        .padding(.horizontal)
                        .id(refreshTrigger)
                    
                    HStack(spacing: 24) {
                        StatCard(label: "Items", value: "\(itemsArray.count)") {
                            showItemsDetail = true
                        }
                        StatCard(label: "Tags", value: "\(Set(itemsArray.flatMap { $0.tags ?? [] }).count)") {
                            showTagsDetail = true
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Delete Box", systemImage: "trash.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .cornerRadius(8)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            
            if showDeleteConfirmation {
                VStack(spacing: 0) {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                        
                        Text("Delete Box?")
                            .font(.headline)
                        
                        Text("This will permanently delete \"\(container.name ?? "Unnamed")\" and all \(itemsArray.count) items. This action cannot be undone.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        HStack(spacing: 12) {
                            Button("Cancel") {
                                showDeleteConfirmation = false
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                            
                            Button(role: .destructive) {
                                deleteBox()
                            } label: {
                                Text("Delete")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.red)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(24)
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.3))
            }
        }
        .navigationTitle("Box Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingBoxPhotoEditor) {
            PhotoEditorSheet(photoPath: container.boxPhotoPath, onSave: { newPath in
                container.boxPhotoPath = newPath
                try? moc.save()
                refreshTrigger = UUID()
            })
        }
        .sheet(isPresented: $showingLocationPhotoEditor) {
            PhotoEditorSheet(photoPath: container.locationPhotoPath, onSave: { newPath in
                container.locationPhotoPath = newPath
                try? moc.save()
                refreshTrigger = UUID()
            })
        }
        .sheet(isPresented: $showItemsDetail) {
            ItemsDetailSheet(items: itemsArray)
        }
        .sheet(isPresented: $showingEditLocation) {
            NavigationStack {
                Form {
                    Section("Location Name") {
                        TextField("e.g., Garage, Attic, Basement", text: $editedLocationName)
                    }
                }
                .navigationTitle("Edit Location")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { showingEditLocation = false }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            container.locationName = editedLocationName.isEmpty ? nil : editedLocationName
                            try? moc.save()
                            refreshTrigger = UUID()
                            showingEditLocation = false
                        }
                    }
                }
            }
        }
    }
    
    private func deleteBox() {
        for item in itemsArray {
            if let path = item.imagePath { PhotoStore.shared.deletePhoto(path: path) }
        }
        if let path = container.boxPhotoPath {
            PhotoStore.shared.deletePhoto(path: path)
        }
        if let path = container.locationPhotoPath {
            PhotoStore.shared.deletePhoto(path: path)
        }
        moc.delete(container)
        do {
            try moc.save()
        } catch {
            print("Error deleting box: \(error)")
        }
        dismiss()
    }
}

struct PhotoEditorSheet: View {
    let photoPath: String?
    let onSave: (String) -> Void
    @State private var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                PhotoPickerButton(label: "Select Photo", onPhotoSelected: { image in
                    selectedImage = image
                })
                .padding()
                
                Spacer()
            }
            .navigationTitle("Update Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if let image = selectedImage,
                           let newPath = PhotoStore.shared.savePhoto(image) {
                            if let oldPath = photoPath {
                                PhotoStore.shared.deletePhoto(path: oldPath)
                            }
                            onSave(newPath)
                        }
                        dismiss()
                    }
                    .disabled(selectedImage == nil)
                }
            }
        }
    }
}

// MARK: - Detail Sheets

struct ItemsDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    let items: [ItemPhoto]
    
    var body: some View {
        NavigationStack {
            VStack {
                if items.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "photo.badge.questionmark")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        Text("No Items")
                            .font(.headline)
                        Text("This box has no items yet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach(items, id: \.id) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                if let imagePath = item.imagePath, let image = PhotoStore.shared.loadPhoto(path: imagePath) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 150)
                                        .clipped()
                                        .cornerRadius(8)
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    if let tags = item.tags, !tags.isEmpty {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Tags:")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            ForEach(tags, id: \.self) { tag in
                                                HStack {
                                                    Image(systemName: "tag.fill")
                                                        .font(.caption2)
                                                        .foregroundColor(.blue)
                                                    Text(tag)
                                                        .font(.caption)
                                                }
                                            }
                                        }
                                    } else {
                                        Text("No tags")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .italic()
                                    }
                                    
                                    if let date = item.createdAt {
                                        Text("Added: \(date.formatted(date: .abbreviated, time: .shortened))")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("📦 Items (\(items.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct TagsDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    let items: [ItemPhoto]
    
    var allTags: [String: Int] {
        var tagCounts: [String: Int] = [:]
        for item in items {
            if let tags = item.tags {
                for tag in tags {
                    tagCounts[tag, default: 0] += 1
                }
            }
        }
        return tagCounts
    }
    
    var sortedTags: [(String, Int)] {
        allTags.sorted { $0.value > $1.value }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                if allTags.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tag.slash")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        Text("No Tags")
                            .font(.headline)
                        Text("This box has no tagged items yet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach(sortedTags, id: \.0) { tag, count in
                            HStack {
                                Image(systemName: "tag.fill")
                                    .foregroundColor(.blue)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tag)
                                        .font(.body)
                                    Text("Used in \(count) item\(count == 1 ? "" : "s")")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("\(count)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(6)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("🏷️ Tags (\(allTags.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct FlexibleList<Items: RandomAccessCollection, Content: View>: View where Items.Element: Hashable {
    let items: Items
    let content: (Items.Element) -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.element) { _, item in
                content(item)
            }
        }
    }
}

extension Array: Identifiable where Element: Hashable {
    public var id: Self { self }
}

#Preview {
    NavigationStack {
        BoxesListView()
    }
    .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
}
