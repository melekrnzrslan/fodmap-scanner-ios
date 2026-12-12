import Foundation

// MARK: - Errors

enum FoodAPIError: LocalizedError {
    case productNotFound
    case networkError(Error)
    case timeout
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .productNotFound:      return "Product not found in database."
        case .networkError(let e):  return e.localizedDescription
        case .timeout:              return "Request timed out. Check your connection."
        case .invalidResponse:      return "Unexpected response from server."
        }
    }
}

// MARK: - Response Models

private struct OFFResponse: Decodable {
    let status: Int?        // 1 = found, 0 = not found (v0/v2)
    let product: OFFProduct?
}

private struct OFFProduct: Decodable {
    let productName:       String?
    let brands:            String?
    let ingredientsText:   String?
    let ingredientsTextEn: String?
    let imageURL:          String?

    enum CodingKeys: String, CodingKey {
        case productName       = "product_name"
        case brands
        case ingredientsText   = "ingredients_text"
        case ingredientsTextEn = "ingredients_text_en"
        case imageURL          = "image_url"
    }
}

// MARK: - Public Model

struct ParsedProduct {
    let barcode:            String
    let productName:        String
    let brandName:          String
    let imageURL:           String
    let ingredientsList:    [String]
    let rawIngredientsText: String
}

// MARK: - Service

actor OpenFoodFactsService {
    static let shared = OpenFoodFactsService()
    private init() {}

    private let baseURL = "https://world.openfoodfacts.org/api/v0/product"

    private lazy var session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest  = 10
        cfg.timeoutIntervalForResource = 10
        return URLSession(configuration: cfg)
    }()

    // MARK: Fetch

    func fetchProduct(barcode: String) async throws -> ParsedProduct {
        let urlString = "\(baseURL)/\(barcode).json"
        guard let url = URL(string: urlString) else { throw FoodAPIError.invalidResponse }

        var request = URLRequest(url: url)
        request.setValue("FODMAPScanner/1.0 (iOS)", forHTTPHeaderField: "User-Agent")

        print("🌐 [API] GET \(urlString)")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let e as URLError where e.code == .timedOut {
            throw FoodAPIError.timeout
        } catch {
            print("❌ [API] Network error: \(error)")
            throw FoodAPIError.networkError(error)
        }

        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        print("🌐 [API] Status: \(statusCode), bytes: \(data.count)")

        guard (200...299).contains(statusCode) else {
            print("❌ [API] Bad status: \(statusCode)")
            throw FoodAPIError.invalidResponse
        }

        let decoded: OFFResponse
        do {
            decoded = try JSONDecoder().decode(OFFResponse.self, from: data)
        } catch {
            print("❌ [API] Decode error: \(error)")
            throw FoodAPIError.invalidResponse
        }

        guard decoded.status == 1, let p = decoded.product else {
            print("⚠️ [API] Product not found for barcode \(barcode), status=\(decoded.status ?? -1)")
            throw FoodAPIError.productNotFound
        }

        let name        = (p.productName ?? "").trimmingCharacters(in: .whitespaces)
        let brand       = p.brands?.components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces) ?? ""
        let rawText     = p.ingredientsTextEn ?? p.ingredientsText ?? ""
        let ingredients = parseIngredients(from: rawText)

        print("✅ [API] Found: \(name.isEmpty ? "Unknown" : name) — \(ingredients.count) ingredients")

        return ParsedProduct(
            barcode:            barcode,
            productName:        name.isEmpty ? "Unknown Product" : name,
            brandName:          brand,
            imageURL:           p.imageURL ?? "",
            ingredientsList:    ingredients,
            rawIngredientsText: rawText
        )
    }

    // MARK: Parse

    private func parseIngredients(from text: String) -> [String] {
        guard !text.isEmpty else { return [] }
        return text
            .replacingOccurrences(of: "(", with: ",")
            .replacingOccurrences(of: ")", with: ",")
            .replacingOccurrences(of: "[", with: ",")
            .replacingOccurrences(of: "]", with: ",")
            .components(separatedBy: CharacterSet(charactersIn: ",;"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { $0.count > 1 }
    }
}
