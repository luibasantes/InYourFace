import Foundation
import AppKit

/// Video conference meeting link with platform detection
struct MeetingLink: Codable, Hashable {
    let url: URL
    let platform: VideoConferencePlatform
    let meetingId: String?
    let password: String?

    // MARK: - Computed Properties
    var displayName: String {
        platform.displayName
    }

    var iconName: String {
        platform.iconName
    }

    var canJoinDirectly: Bool {
        platform.supportsDeepLinking
    }

    // MARK: - Methods
    /// Opens the meeting link in the appropriate application
    func open() {
        if canJoinDirectly, let deepLink = platform.deepLink(for: url) {
            NSWorkspace.shared.open(deepLink)
        } else {
            NSWorkspace.shared.open(url)
        }
    }
}

/// Supported video conference platforms
enum VideoConferencePlatform: String, Codable, CaseIterable {
    // Popular platforms
    case googleMeet = "meet.google.com"
    case zoom = "zoom.us"
    case microsoftTeams = "teams.microsoft.com"
    case webex = "webex.com"
    case slack = "slack.com"

    // Other platforms
    case discord = "discord.gg"
    case whereby = "whereby.com"
    case around = "around.co"
    case jitsi = "meet.jit.si"
    case bluejeans = "bluejeans.com"
    case gotomeeting = "gotomeeting.com"
    case ringcentral = "meetings.ringcentral.com"
    case skype = "join.skype.com"
    case facetime = "facetime.apple.com"
    case chime = "chime.aws"
    case gather = "gather.town"
    case spatial = "spatial.chat"
    case unknown

    var displayName: String {
        switch self {
        case .googleMeet: return "Google Meet"
        case .zoom: return "Zoom"
        case .microsoftTeams: return "Microsoft Teams"
        case .webex: return "Webex"
        case .slack: return "Slack"
        case .discord: return "Discord"
        case .whereby: return "Whereby"
        case .around: return "Around"
        case .jitsi: return "Jitsi Meet"
        case .bluejeans: return "BlueJeans"
        case .gotomeeting: return "GoToMeeting"
        case .ringcentral: return "RingCentral"
        case .skype: return "Skype"
        case .facetime: return "FaceTime"
        case .chime: return "Amazon Chime"
        case .gather: return "Gather"
        case .spatial: return "Spatial Chat"
        case .unknown: return "Video Call"
        }
    }

    var iconName: String {
        // SF Symbol names
        switch self {
        case .googleMeet: return "video.fill"
        case .zoom: return "video.fill"
        case .microsoftTeams: return "video.fill"
        default: return "video"
        }
    }

    var supportsDeepLinking: Bool {
        switch self {
        case .zoom, .microsoftTeams, .slack, .discord:
            return true
        default:
            return false
        }
    }

    func deepLink(for url: URL) -> URL? {
        switch self {
        case .zoom:
            return URL(string: url.absoluteString.replacingOccurrences(of: "https://", with: "zoommtg://"))
        case .microsoftTeams:
            return URL(string: "msteams://" + url.absoluteString.replacingOccurrences(of: "https://teams.microsoft.com/", with: ""))
        case .slack:
            return URL(string: url.absoluteString.replacingOccurrences(of: "https://", with: "slack://"))
        default:
            return nil
        }
    }

    /// Detect platform from URL
    static func detect(from url: URL) -> VideoConferencePlatform {
        let host = url.host?.lowercased() ?? ""

        for platform in VideoConferencePlatform.allCases {
            if host.contains(platform.rawValue) {
                return platform
            }
        }

        return .unknown
    }
}
