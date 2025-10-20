import Foundation

/// Utility to detect and extract meeting links from event descriptions
class MeetingLinkDetector {

    /// Extract meeting link from text
    static func extract(from text: String) -> MeetingLink? {
        // Find all URLs in text
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let matches = detector?.matches(in: text, range: NSRange(text.startIndex..., in: text))

        // Check each URL for video conference platforms
        for match in matches ?? [] {
            guard let range = Range(match.range, in: text),
                  let url = URL(string: String(text[range])) else {
                continue
            }

            let platform = VideoConferencePlatform.detect(from: url)

            // Skip unknown platforms
            if platform != .unknown {
                let meetingId = extractMeetingId(from: url, platform: platform)
                let password = extractPassword(from: text, near: url)

                return MeetingLink(
                    url: url,
                    platform: platform,
                    meetingId: meetingId,
                    password: password
                )
            }
        }

        return nil
    }

    /// Extract meeting ID from URL based on platform
    private static func extractMeetingId(from url: URL, platform: VideoConferencePlatform) -> String? {
        switch platform {
        case .zoom:
            // Zoom: https://zoom.us/j/123456789
            let pathComponents = url.pathComponents
            if let index = pathComponents.firstIndex(of: "j"),
               index + 1 < pathComponents.count {
                return pathComponents[index + 1]
            }

        case .googleMeet:
            // Google Meet: https://meet.google.com/abc-defg-hij
            return url.lastPathComponent

        case .microsoftTeams:
            // Teams: Extract from query parameters
            if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let threadId = components.queryItems?.first(where: { $0.name == "threadId" })?.value {
                return threadId
            }

        default:
            break
        }

        return nil
    }

    /// Try to find password in text near the URL
    private static func extractPassword(from text: String, near url: URL) -> String? {
        let urlString = url.absoluteString
        guard let urlRange = text.range(of: urlString) else { return nil }

        // Look in the 200 characters after the URL
        let searchStart = urlRange.upperBound
        let searchEnd = text.index(searchStart, offsetBy: 200, limitedBy: text.endIndex) ?? text.endIndex
        let searchText = String(text[searchStart..<searchEnd])

        // Common password patterns
        let patterns = [
            "password[:\\s]+([0-9a-zA-Z]+)",
            "passcode[:\\s]+([0-9a-zA-Z]+)",
            "pwd[:\\s]+([0-9a-zA-Z]+)",
            "Meeting ID: \\d+\\s+Passcode: ([0-9a-zA-Z]+)"
        ]

        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
               let match = regex.firstMatch(in: searchText, range: NSRange(searchText.startIndex..., in: searchText)),
               match.numberOfRanges > 1,
               let passwordRange = Range(match.range(at: 1), in: searchText) {
                return String(searchText[passwordRange])
            }
        }

        return nil
    }

    /// Extract meeting link from Google Calendar conferenceData
    static func extractFromConferenceData(_ conferenceData: Any?) -> MeetingLink? {
        // TODO: Implement when we add Google Calendar API models
        return nil
    }
}
