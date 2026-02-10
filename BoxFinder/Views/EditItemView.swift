import SwiftUI
import CoreData

struct EditItemView: View {
    @Environment(\.managedObjectContext) private var moc
    @Environment(\.dismiss) var dismiss
    let item: ItemPhoto
    @State private var tagInput = ""
    @State private var tags: [String] = []
    @State private var newImage: UIImage?
    
    var existingTags: [String] {
        guard let container = item.container else { return [] }
        var allTags = Set<String>()
        if let items = container.items?.allObjects as? [ItemPhoto] {
            for i in items {
                if let itemTags = i.tags as? [String] {
                    for tag in itemTags {
                        allTags.insert(tag)
                    }
                }
            }
        }
        let filtered = allTags.filter { !tags.contains($0) }
        return filtered.sorted()
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Item Photo") {
                    if let imagePath = item.imagePath, let image = PhotoStore.shared.loadPhoto(path: imagePath) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(10)
                    }
                    
                    PhotoPickerButton(label: "Replace Photo", onPhotoSelected: { image in
                        newImage = image
                    })
                }
                
                Section("Tags (\(tags.count))") {
                    HStack {
                        TextField("Add a tag", text: $tagInput)
                            .autocorrectionDisabled()
                        Button(action: addTag) {
                            Image(systemName: "plus.circle.fill")
                        }
                        .disabled(tagInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    
                    if !tags.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(tags, id: \.self) { tag in
                                HStack {
                                    Image(systemName: "tag.fill")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    Text(tag)
                                        .font(.body)
                                    Spacer()
                                    Button(action: { tags.removeAll { $0 == tag } }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.red)
                                    }
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(6)
                            }
                        }
                    } else {
                        Text("No tags added yet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                    
                    if !existingTags.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Existing Tags")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fontWeight(.medium)
                            FlexibleList(items: existingTags) { tag in
                                Button(action: { 
                                    if !tags.contains(tag) {
                                        tags.append(tag)
                                    }
                                }) {
                                    Text(tag)
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.orange.opacity(0.1))
                                        .cornerRadius(8)
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                }
            }
            .onAppear {
                tags = item.tags ?? []
            }
        }
    }
    
    private func addTag() {
        let trimmed = tagInput.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty && !tags.contains(trimmed) {
            tags.append(trimmed)
            tagInput = ""
        }
    }
    
    private func saveChanges() {
        if let newImage = newImage, let newPath = PhotoStore.shared.savePhoto(newImage) {
            if let oldPath = item.imagePath {
                PhotoStore.shared.deletePhoto(path: oldPath)
            }
            item.imagePath = newPath
        }
        
        item.tags = tags.isEmpty ? [] : tags
        
        do {
            try moc.save()
            print("✅ Item updated with tags: \(tags)")
        } catch {
            print("❌ Error saving item changes: \(error.localizedDescription)")
        }
        
        dismiss()
    }
}

#Preview {
    EditItemView(item: ItemPhoto(context: CoreDataStack.shared.viewContext))
        .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
}
