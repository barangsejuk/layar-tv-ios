import Foundation

enum M3UParser {
    static func parse(text: String, countryCode: String?) -> [Channel] {
        let lines = text.components(separatedBy: .newlines)
        var channels: [Channel] = []
        var seenIDs = Set<String>()

        var pendingName: String?
        var pendingTvgId: String = ""
        var pendingLogo: String = ""
        var pendingGroup: String = ""
        var pendingReferrer: String?
        var pendingUserAgent: String?

        for rawLine in lines {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty { continue }

            if line.hasPrefix("#EXTINF:") {
                pendingTvgId = extractAttribute("tvg-id", from: line) ?? ""
                pendingLogo = extractAttribute("tvg-logo", from: line) ?? ""
                pendingGroup = extractAttribute("group-title", from: line) ?? ""
                pendingReferrer = nonEmpty(extractAttribute("http-referrer", from: line))
                pendingUserAgent = nonEmpty(
                    extractAttribute("http-user-agent", from: line)
                        ?? extractAttribute("user-agent", from: line)
                )

                if let commaIndex = line.lastIndex(of: ",") {
                    let afterComma = line[line.index(after: commaIndex)...]
                    let cleaned = afterComma.trimmingCharacters(in: .whitespacesAndNewlines)
                    pendingName = cleaned.isEmpty ? "Unknown Channel" : cleaned
                } else {
                    pendingName = "Unknown Channel"
                }
            } else if line.hasPrefix("#EXTVLCOPT:") {
                let option = String(line.dropFirst("#EXTVLCOPT:".count))
                if let value = extractOptionValue(prefix: "http-referrer=", from: option) {
                    pendingReferrer = nonEmpty(value)
                } else if let value = extractOptionValue(prefix: "http-user-agent=", from: option) {
                    pendingUserAgent = nonEmpty(value)
                }
            } else if !line.hasPrefix("#"), let name = pendingName {
                if let url = URL(string: line),
                   let scheme = url.scheme?.lowercased(),
                   (scheme == "http" || scheme == "https") {
                    let logoURL: URL? = pendingLogo.isEmpty ? nil : URL(string: pendingLogo)
                    let category = ChannelCategory.guess(name: name, group: pendingGroup)
                    let channel = Channel(
                        name: name,
                        tvgId: pendingTvgId,
                        logoURL: logoURL,
                        groupTitle: pendingGroup,
                        category: category,
                        countryCode: countryCode,
                        streamURL: url,
                        httpReferrer: pendingReferrer,
                        httpUserAgent: pendingUserAgent
                    )
                    if seenIDs.insert(channel.id).inserted {
                        channels.append(channel)
                    }
                }

                pendingName = nil
                pendingTvgId = ""
                pendingLogo = ""
                pendingGroup = ""
                pendingReferrer = nil
                pendingUserAgent = nil
            }
        }

        return channels
    }

    private static func extractAttribute(_ key: String, from line: String) -> String? {
        let token = "\(key)=\""
        guard let keyRange = line.range(of: token, options: .caseInsensitive) else {
            return nil
        }
        let remainder = line[keyRange.upperBound...]
        guard let endQuote = remainder.firstIndex(of: "\"") else {
            return nil
        }
        return String(remainder[..<endQuote])
    }

    private static func extractOptionValue(prefix: String, from option: String) -> String? {
        guard option.lowercased().hasPrefix(prefix) else { return nil }
        return String(option.dropFirst(prefix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
