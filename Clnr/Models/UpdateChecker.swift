import Foundation
import AppKit

struct GitHubRelease: Codable {
    let tagName: String
    let name: String
    let body: String
    let htmlUrl: String
    let publishedAt: String
    let assets: [ReleaseAsset]
    
    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case name
        case body
        case htmlUrl = "html_url"
        case publishedAt = "published_at"
        case assets
    }
}

struct ReleaseAsset: Codable {
    let name: String
    let browserDownloadUrl: String
    
    enum CodingKeys: String, CodingKey {
        case name
        case browserDownloadUrl = "browser_download_url"
    }
}

class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()
    
    @Published var isChecking = false
    @Published var updateAvailable = false
    @Published var latestVersion: String?
    @Published var releaseNotes: String?
    @Published var downloadUrl: String?
    @Published var errorMessage: String?
    
    private let githubRepo = "KoddlyCom/clnr"
    private let apiURL = "https://api.github.com/repos/KoddlyCom/clnr/releases/latest"
    
    private init() {}
    
    var currentVersion: String {
        // Get version from Bundle
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            return version
        }
        // Fallback to hardcoded version
        return "1.0.0"
    }
    
    func checkForUpdates() async {
        await MainActor.run {
            isChecking = true
            errorMessage = nil
            updateAvailable = false
        }
        
        guard let url = URL(string: apiURL) else {
            await MainActor.run {
                errorMessage = "Invalid API URL"
                isChecking = false
            }
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github.v3+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 10.0
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                    isChecking = false
                }
                return
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 404 {
                        errorMessage = "No releases found"
                    } else {
                        errorMessage = "Failed to check for updates (Status: \(httpResponse.statusCode))"
                    }
                    isChecking = false
                }
                return
            }
            
            let decoder = JSONDecoder()
            let release = try decoder.decode(GitHubRelease.self, from: data)
            
            let remoteVersion = cleanVersion(release.tagName)
            let localVersion = cleanVersion(currentVersion)
            
            await MainActor.run {
                latestVersion = remoteVersion
                releaseNotes = release.body
                downloadUrl = release.htmlUrl
                
                if isVersionNewer(remoteVersion, than: localVersion) {
                    updateAvailable = true
                } else {
                    updateAvailable = false
                }
                
                isChecking = false
            }
            
        } catch {
            await MainActor.run {
                errorMessage = "Failed to check for updates: \(error.localizedDescription)"
                isChecking = false
            }
        }
    }
    
    private func cleanVersion(_ version: String) -> String {
        // Remove 'v' prefix if present (e.g., "v1.0.0" -> "1.0.0")
        return version.replacingOccurrences(of: "^v", with: "", options: .regularExpression)
    }
    
    private func isVersionNewer(_ remote: String, than local: String) -> Bool {
        let remoteParts = remote.split(separator: ".").compactMap { Int($0) }
        let localParts = local.split(separator: ".").compactMap { Int($0) }
        
        let maxLength = max(remoteParts.count, localParts.count)
        
        for i in 0..<maxLength {
            let remotePart = i < remoteParts.count ? remoteParts[i] : 0
            let localPart = i < localParts.count ? localParts[i] : 0
            
            if remotePart > localPart {
                return true
            } else if remotePart < localPart {
                return false
            }
        }
        
        return false // Versions are equal
    }
    
    func openDownloadPage() {
        let urlString = downloadUrl ?? "https://github.com/\(githubRepo)/releases/latest"
        guard let url = URL(string: urlString) else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}

