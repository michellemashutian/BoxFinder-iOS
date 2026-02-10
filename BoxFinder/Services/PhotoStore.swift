import Foundation
import UIKit

class PhotoStore {
    static let shared = PhotoStore()
    
    private let photoDirectory = "BoxFinderPhotos"
    
    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var photosURL: URL {
        let url = documentsURL.appendingPathComponent(photoDirectory)
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    func savePhoto(_ image: UIImage) -> String? {
        guard let jpegData = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        let fileName = "\(UUID().uuidString).jpg"
        let fileURL = photosURL.appendingPathComponent(fileName)
        
        do {
            try jpegData.write(to: fileURL)
            return "\(photoDirectory)/\(fileName)"
        } catch {
            print("Error saving photo: \(error)")
            return nil
        }
    }
    
    func loadPhoto(path: String) -> UIImage? {
        let fileURL = documentsURL.appendingPathComponent(path)
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        return UIImage(contentsOfFile: fileURL.path)
    }
    
    func deletePhoto(path: String) {
        let fileURL = documentsURL.appendingPathComponent(path)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
