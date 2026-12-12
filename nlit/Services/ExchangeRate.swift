import Foundation

final class ExchangeRate {
    static let shared = ExchangeRate()

    /// Units of each currency per 1 USD. Seeded with a static fallback and
    /// refreshed from the live API by `fetchRates()`.
    private(set) var unitsPerUSD: [String: Decimal]

    private let localRatesURL: URL
    private let frankfurterFallbackURL = URL(string: "https://api.frankfurter.dev/v2/rates?base=USD")!

    private let fallback: [String: Decimal] = [
        "USD": 1,
        "VND": 26055,
        "GBP": 0.73786,
        "EUR": 0.86071,
        "JPY": 150,
        "CNY": 7.2,
        "SGD": 1.35,
        "AUD": 1.52,
        "CAD": 1.36,
        "INR": 83,
        "KRW": 1350
    ]

    private init() {
        var rates = fallback
        rates["USD"] = 1
        self.unitsPerUSD = rates
        self.localRatesURL = APIConfiguration.baseURL.appendingPathComponent("/api/rates")
    }

    /// Fetches the latest USD-based rates. Keeps the fallback on failure.
    func fetchRates() async {
        do {
            let (data, _) = try await URLSession.shared.data(from: localRatesURL)
            let response = try JSONDecoder().decode(ApiResponse<LocalRatesResponse>.self, from: data)
            if let localRates = response.data?.rates {
                var rates: [String: Decimal] = ["USD": 1]
                for (code, value) in localRates {
                    rates[code.uppercased()] = value
                }
                self.unitsPerUSD = rates
                return
            }
        } catch {
            // Fall through to the Frankfurter fallback.
        }

        // Fallback: external Frankfurter API
        do {
            let (data, _) = try await URLSession.shared.data(from: frankfurterFallbackURL)
            let entries = try JSONDecoder().decode([FrankfurterRate].self, from: data)
            var rates: [String: Decimal] = ["USD": 1]
            for entry in entries {
                rates[entry.quote.uppercased()] = entry.rate
            }
            self.unitsPerUSD = rates
        } catch {
            // Keep the existing (fallback) rates on failure.
        }
    }

    /// Converts an amount from the given currency into USD.
    /// Unknown currencies are treated as USD (rate 1) to avoid data loss.
    func toUSD(_ amount: Decimal, from currency: String) -> Decimal {
        let code = currency.uppercased()
        guard let units = unitsPerUSD[code], units != 0 else {
            return amount
        }
        return amount / units
    }
    
    /// Converts an amount from one currency to another.
    /// Unknown currencies are treated as USD (rate 1) to avoid data loss.
    /// - Parameters:
    ///   - amount: The amount to convert
    ///   - fromCurrency: The source currency code (e.g., "USD", "EUR", "VND")
    ///   - toCurrency: The target currency code (e.g., "USD", "EUR", "VND")
    /// - Returns: The converted amount in the target currency
    func convert(_ amount: Decimal, from fromCurrency: String, to toCurrency: String) -> Decimal {
        let fromCode = fromCurrency.uppercased()
        let toCode = toCurrency.uppercased()
        
        // If same currency, return as-is
        if fromCode == toCode {
            return amount
        }
        
        // Convert to USD first (if not already USD)
        let amountInUSD: Decimal
        if fromCode == "USD" {
            amountInUSD = amount
        } else {
            amountInUSD = toUSD(amount, from: fromCurrency)
        }
        
        // Convert from USD to target currency
        if toCode == "USD" {
            return amountInUSD
        } else {
            guard let units = unitsPerUSD[toCode], units != 0 else {
                return amountInUSD // Default to USD if target currency unknown
            }
            return amountInUSD * units
        }
    }
}

private struct LocalRatesResponse: Decodable {
    let rates: [String: Decimal]
}

private struct FrankfurterRate: Decodable {
    let quote: String
    let rate: Decimal

    enum CodingKeys: String, CodingKey {
        case quote
        case rate
    }
}
