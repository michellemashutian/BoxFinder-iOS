import SwiftUI
import CoreData

struct AddItemView: View {
    @Environment(\.managedObjectContext) private var moc
    @Environment(\.dismiss) var dismiss
    @State private var selectedImage: UIImage?
    @State private var tagInput = ""
    @State private var tags: [String] = []
    let container: Container
    
    var existingTags: [String] {
        var allTags = Set<String>()
        if let items = container.items?.allObjects as? [ItemPhoto] {
            for item in items {
                if let itemTags = item.tags as? [String] {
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
                    PhotoPickerButton(label: "Select Item Photo", onPhotoSelected: { image in
                        selectedImage = image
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
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveItem()
                    }
                    .disabled(selectedImage == nil)
                }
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
    
    private func saveItem() {
        guard let image = selectedImage,
              let imagePath = PhotoStore.shared.savePhoto(image) else { return }
        
        let itemPhoto = ItemPhoto(context: moc)
        itemPhoto.id = UUID().uuidString
        itemPhoto.imagePath = imagePath
        // Ensure tags are properly set - use non-empty array or nil
        itemPhoto.tags = tags.isEmpty ? nil : tags
        itemPhoto.createdAt = Date()
        container.addToItems(itemPhoto)
        
        do {
            try moc.save()
            print("✅ Item saved successfully")
            print("   - ID: \(itemPhoto.id ?? "unknown")")
            print("   - Tags saved: \(itemPhoto.tags ?? [])")
        } catch {
            print("❌ Error saving item: \(error.localizedDescription)")
        }
        
        dismiss()
    }
}

#Preview {
    AddItemView(container: Container(context: CoreDataStack.shared.viewContext))
        .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
}
