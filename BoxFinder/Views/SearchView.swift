import SwiftUI
import CoreData

struct SearchView: View {
    @Environment(\.managedObjectContext) private var moc
    @FetchRequest(
        entity: Container.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Container.createdAt, ascending: false)]
    ) var containers: FetchedResults<Container>
    @State private var searchText = ""
    
    var searchResults: [Container] {
        if searchText.isEmpty {
            return Array(containers)
        }
        return containers.filter { container in
            let itemsArray = (container.items?.allObjects as? [ItemPhoto]) ?? []
            let nameMatch = (container.name ?? "").localizedCaseInsensitiveContains(searchText)
            let locationMatch = (container.locationName ?? "").localizedCaseInsensitiveContains(searchText)
            let tagsMatch = itemsArray.contains { item in
                if let tags = item.tags {
                    return tags.contains { tag in tag.localizedCaseInsensitiveContains(searchText) }
                }
                return false
            }
            return nameMatch || locationMatch || tagsMatch
        }
    }
    
    var locationGroups: [(location: String, count: Int)] {
        var groupDict: [String: Int] = [:]
        for container in containers {
            let location = container.locationName ?? "No Location"
            groupDict[location, default: 0] += 1
        }
        return groupDict.sorted { $0.value > $1.value }.map { (location: $0.key, count: $0.value) }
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
                
                VStack(spacing: 16) {
                    SearchBar(text: $searchText)
                        .padding(.horizontal)
                    
                    if searchText.isEmpty {
                        VStack(spacing: 0) {
                            ScrollView {
                                VStack(spacing: 24) {
                                    VStack(spacing: 12) {
                                        Image(systemName: "magnifyingglass")
                                            .font(.system(size: 60))
                                            .foregroundColor(.green.opacity(0.6))
                                        
                                        VStack(spacing: 8) {
                                            Text("Search Boxes & Tags")
                                                .font(.system(size: 22, weight: .bold))
                                            Text("Find boxes by name, location, or item tags")
                                                .font(.body)
                                                .foregroundColor(.secondary)
                                                .multilineTextAlignment(.center)
                                        }
                                    }
                                    .padding(.vertical, 20)
                                    
                                    if !locationGroups.isEmpty {
                                        VStack(alignment: .leading, spacing: 12) {
                                            HStack {
                                                Image(systemName: "location.fill")
                                                    .font(.system(size: 14, weight: .semibold))
                                                    .foregroundColor(.orange)
                                                Text("Browse by Location")
                                                    .font(.system(size: 16, weight: .semibold))
                                                Spacer()
                                            }
                                            
                                            VStack(spacing: 8) {
                                                ForEach(locationGroups, id: \.location) { location, count in
                                                    NavigationLink(destination: SearchResultsView(filterLocation: location, containers: Array(containers))) {
                                                        HStack(spacing: 12) {
                                                            VStack(alignment: .leading, spacing: 4) {
                                                                Text(location)
                                                                    .font(.system(size: 16, weight: .semibold))
                                                                    .foregroundColor(.primary)
                                                                Text("\(count) box\(count == 1 ? "" : "es")")
                                                                    .font(.system(size: 13, weight: .regular))
                                                                    .foregroundColor(.secondary)
                                                            }
                                                            Spacer()
                                                            HStack(spacing: 8) {
                                                                Image(systemName: "archivebox.fill")
                                                                    .font(.system(size: 14))
                                                                    .foregroundColor(.blue)
                                                                Image(systemName: "chevron.right")
                                                                    .font(.system(size: 12, weight: .semibold))
                                                                    .foregroundColor(.gray.opacity(0.5))
                                                            }
                                                        }
                                                        .padding(12)
                                                        .background(Color(.systemBackground))
                                                        .cornerRadius(10)
                                                    }
                                                }
                                            }
                                        }
                                        .padding(16)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(Color(.systemGray6))
                                        )
                                        .padding(.horizontal)
                                    }
                                }
                            }
                        }
                    } else if searchResults.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "magnifyingglass.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.red.opacity(0.6))
                            
                            VStack(spacing: 8) {
                                Text("No Results")
                                    .font(.system(size: 22, weight: .bold))
                                Text("No boxes match \"\(searchText)\"")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    } else {
                        List(searchResults, id: \.id) { container in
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
                                                        Color.green.opacity(0.2),
                                                        Color.green.opacity(0.1)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .cornerRadius(12)
                                            .foregroundColor(.green)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(container.name ?? "")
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
                                                .foregroundColor(.green)
                                                .foregroundColor(.secondary)
                                            if itemsCount > 0 {
                                                Label("\(tagsSet.count)", systemImage: "tag")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .listStyle(.insetGrouped)
                        
                    }
                }
            }
            .navigationTitle("🔍 Search")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SearchResultsView: View {
    let filterLocation: String
    let containers: [Container]
    @Environment(\.dismiss) var dismiss
    
    var filteredContainers: [Container] {
        containers.filter { container in
            (container.locationName ?? "No Location") == filterLocation
        }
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
                
                if filteredContainers.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "archivebox")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        VStack(spacing: 8) {
                            Text("No Boxes")
                                .font(.system(size: 22, weight: .bold))
                            Text("No boxes in \(filterLocation)")
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List(filteredContainers, id: \.id) { container in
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
                                                    Color.green.opacity(0.2),
                                                    Color.green.opacity(0.1)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .cornerRadius(12)
                                        .foregroundColor(.green)
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(container.name ?? "")
                                        .font(.system(size: 17, weight: .semibold))
                                    HStack(spacing: 14) {
                                        Label("\(itemsCount)", systemImage: "photo.stack.fill")
                                            .font(.caption)
                                            .foregroundColor(.green)
                                        if itemsCount > 0 {
                                            Label("\(tagsSet.count)", systemImage: "tag")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("📍 \(filterLocation)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search by box name, location, or tag", text: $text)
                .textFieldStyle(.roundedBorder)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(Color(.systemBackground))
        .cornerRadius(10)
    }
}

#Preview {
    SearchView()
        .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
}
