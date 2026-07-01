import Foundation

/// Translation provider using DeepL's REST API — the only translation
/// backend on this app's macOS 12.3 floor, since Apple's on-device
/// Translation framework requires macOS 14.4+. Used whenever the user
/// supplies their own API key; never a hardcoded one.
final class DeepLTranslationProvider: TranslationProviding {
    private let apiKey: String
    private let session: URLSession
    private let endpoint = URL(string: "https://api-free.deepl.com/v2/translate")!

    init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    func translate(text: String, source: String?, target: String) async throws -> TranslationResult {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("DeepL-Auth-Key \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = formBody(text: text, source: source, target: target)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw TranslationError.requestFailed(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            throw TranslationError.requestFailed("DeepL request failed with a non-2xx response.")
        }

        do {
            let decoded = try JSONDecoder().decode(DeepLResponse.self, from: data)
            guard let first = decoded.translations.first else {
                throw TranslationError.requestFailed("DeepL returned no translations.")
            }
            return TranslationResult(
                translatedText: first.text,
                sourceLanguage: first.detectedSourceLanguage?.lowercased(),
                targetLanguage: target
            )
        } catch let error as TranslationError {
            throw error
        } catch {
            throw TranslationError.requestFailed("Couldn't parse DeepL's response.")
        }
    }

    /// `.urlQueryAllowed` leaves reserved characters like `&`, `=`, and `+`
    /// unescaped (they're valid in a URL query per RFC 3986), which would
    /// corrupt an `application/x-www-form-urlencoded` body if the recognized
    /// text contains any of them. Encode against the stricter unreserved set instead.
    private static let formValueAllowedCharacters: CharacterSet = {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return allowed
    }()

    private func formBody(text: String, source: String?, target: String) -> Data? {
        var params = ["text": text, "target_lang": target.uppercased()]
        if let source {
            params["source_lang"] = source.uppercased()
        }
        return params
            .map { key, value in
                let encodedValue = value.addingPercentEncoding(withAllowedCharacters: Self.formValueAllowedCharacters) ?? value
                return "\(key)=\(encodedValue)"
            }
            .joined(separator: "&")
            .data(using: .utf8)
    }

    private struct DeepLResponse: Decodable {
        struct Translation: Decodable {
            let text: String
            let detectedSourceLanguage: String?

            enum CodingKeys: String, CodingKey {
                case text
                case detectedSourceLanguage = "detected_source_language"
            }
        }
        let translations: [Translation]
    }
}
