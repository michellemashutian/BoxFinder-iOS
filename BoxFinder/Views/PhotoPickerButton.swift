import SwiftUI

struct PhotoPickerButton: View {
    let label: String
    let onPhotoSelected: (UIImage) -> Void
    @State private var selectedImage: UIImage?
    @State private var showSourceSelection = false
    @State private var selectedSourceType: UIImagePickerController.SourceType = .photoLibrary
    @State private var showImagePicker = false
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                    showSourceSelection = true
                }
            }) {
                HStack {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 16, weight: .semibold))
                    Text(label)
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Image(systemName: "plus.circle")
                        .font(.system(size: 16))
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.blue.opacity(0.8),
                            Color.blue.opacity(0.6)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
                .shadow(color: Color.blue.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            .scaleEffect(isPressed ? 0.97 : 1.0)
            
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipped()
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.1), radius: 6)
            }
        }
        .actionSheet(isPresented: $showSourceSelection) {
            ActionSheet(title: Text("Select Photo Source"), buttons: [
                .default(Text("📷 Take Photo")) {
                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                        selectedSourceType = .camera
                        showImagePicker = true
                    }
                },
                .default(Text("🖼️ Choose from Library")) {
                    selectedSourceType = .photoLibrary
                    showImagePicker = true
                },
                .cancel()
            ])
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(
                image: $selectedImage,
                onImagePicked: onPhotoSelected,
                sourceType: selectedSourceType
            )
        }
    }
}

#Preview {
    PhotoPickerButton(label: "Take Box Photo", onPhotoSelected: { _ in })
}
