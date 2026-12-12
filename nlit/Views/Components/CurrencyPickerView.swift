import SwiftUI

struct CurrencyData: Identifiable, Hashable {
    let id = UUID()
    let code: String
}

enum CurrencyList {
    static let all: [CurrencyData] = [
        CurrencyData(code: "AED"), CurrencyData(code: "AFN"), CurrencyData(code: "ALL"), CurrencyData(code: "AMD"),
        CurrencyData(code: "ANG"), CurrencyData(code: "AOA"), CurrencyData(code: "ARS"), CurrencyData(code: "AUD"),
        CurrencyData(code: "AWG"), CurrencyData(code: "AZN"), CurrencyData(code: "BAM"), CurrencyData(code: "BBD"),
        CurrencyData(code: "BDT"), CurrencyData(code: "BHD"), CurrencyData(code: "BIF"), CurrencyData(code: "BMD"),
        CurrencyData(code: "BND"), CurrencyData(code: "BOB"), CurrencyData(code: "BRL"), CurrencyData(code: "BSD"),
        CurrencyData(code: "BTN"), CurrencyData(code: "BWP"), CurrencyData(code: "BYN"), CurrencyData(code: "BZD"),
        CurrencyData(code: "CAD"), CurrencyData(code: "CDF"), CurrencyData(code: "CHF"), CurrencyData(code: "CLP"),
        CurrencyData(code: "CNH"), CurrencyData(code: "CNY"), CurrencyData(code: "COP"), CurrencyData(code: "CRC"),
        CurrencyData(code: "CUP"), CurrencyData(code: "CVE"), CurrencyData(code: "CZK"), CurrencyData(code: "DJF"),
        CurrencyData(code: "DKK"), CurrencyData(code: "DOP"), CurrencyData(code: "DZD"), CurrencyData(code: "EGP"),
        CurrencyData(code: "ERN"), CurrencyData(code: "ETB"), CurrencyData(code: "EUR"), CurrencyData(code: "FJD"),
        CurrencyData(code: "FKP"), CurrencyData(code: "GBP"), CurrencyData(code: "GEL"), CurrencyData(code: "GGP"),
        CurrencyData(code: "GHS"), CurrencyData(code: "GIP"), CurrencyData(code: "GMD"), CurrencyData(code: "GNF"),
        CurrencyData(code: "GTQ"), CurrencyData(code: "GYD"), CurrencyData(code: "HKD"), CurrencyData(code: "HNL"),
        CurrencyData(code: "HTG"), CurrencyData(code: "HUF"), CurrencyData(code: "IDR"), CurrencyData(code: "ILS"),
        CurrencyData(code: "IMP"), CurrencyData(code: "INR"), CurrencyData(code: "IQD"), CurrencyData(code: "IRR"),
        CurrencyData(code: "ISK"), CurrencyData(code: "JEP"), CurrencyData(code: "JMD"), CurrencyData(code: "JOD"),
        CurrencyData(code: "JPY"), CurrencyData(code: "KES"), CurrencyData(code: "KGS"), CurrencyData(code: "KHR"),
        CurrencyData(code: "KMF"), CurrencyData(code: "KPW"), CurrencyData(code: "KRW"), CurrencyData(code: "KWD"),
        CurrencyData(code: "KYD"), CurrencyData(code: "KZT"), CurrencyData(code: "LAK"), CurrencyData(code: "LBP"),
        CurrencyData(code: "LKR"), CurrencyData(code: "LRD"), CurrencyData(code: "LSL"), CurrencyData(code: "LYD"),
        CurrencyData(code: "MAD"), CurrencyData(code: "MDL"), CurrencyData(code: "MGA"), CurrencyData(code: "MKD"),
        CurrencyData(code: "MMK"), CurrencyData(code: "MNT"), CurrencyData(code: "MOP"), CurrencyData(code: "MRO"),
        CurrencyData(code: "MRU"), CurrencyData(code: "MUR"), CurrencyData(code: "MVR"), CurrencyData(code: "MWK"),
        CurrencyData(code: "MXN"), CurrencyData(code: "MYR"), CurrencyData(code: "MZN"), CurrencyData(code: "NAD"),
        CurrencyData(code: "NGN"), CurrencyData(code: "NIO"), CurrencyData(code: "NOK"), CurrencyData(code: "NPR"),
        CurrencyData(code: "NZD"), CurrencyData(code: "OMR"), CurrencyData(code: "PAB"), CurrencyData(code: "PEN"),
        CurrencyData(code: "PGK"), CurrencyData(code: "PHP"), CurrencyData(code: "PKR"), CurrencyData(code: "PLN"),
        CurrencyData(code: "PYG"), CurrencyData(code: "QAR"), CurrencyData(code: "RON"), CurrencyData(code: "RSD"),
        CurrencyData(code: "RUB"), CurrencyData(code: "RWF"), CurrencyData(code: "SAR"), CurrencyData(code: "SBD"),
        CurrencyData(code: "SCR"), CurrencyData(code: "SDG"), CurrencyData(code: "SEK"), CurrencyData(code: "SGD"),
        CurrencyData(code: "SHP"), CurrencyData(code: "SLE"), CurrencyData(code: "SOS"), CurrencyData(code: "SRD"),
        CurrencyData(code: "SSP"), CurrencyData(code: "STN"), CurrencyData(code: "SVC"), CurrencyData(code: "SYP"),
        CurrencyData(code: "SZL"), CurrencyData(code: "THB"), CurrencyData(code: "TJS"), CurrencyData(code: "TMT"),
        CurrencyData(code: "TND"), CurrencyData(code: "TOP"), CurrencyData(code: "TRY"), CurrencyData(code: "TTD"),
        CurrencyData(code: "TWD"), CurrencyData(code: "TZS"), CurrencyData(code: "UAH"), CurrencyData(code: "UGX"),
        CurrencyData(code: "USD"), CurrencyData(code: "UYU"), CurrencyData(code: "UZS"), CurrencyData(code: "VES"),
        CurrencyData(code: "VND"), CurrencyData(code: "VUV"), CurrencyData(code: "WST"), CurrencyData(code: "XAF"),
        CurrencyData(code: "XCD"), CurrencyData(code: "XCG"), CurrencyData(code: "XOF"), CurrencyData(code: "XPF"),
        CurrencyData(code: "YER"), CurrencyData(code: "ZAR"), CurrencyData(code: "ZMW"), CurrencyData(code: "ZWG")
    ]

    static let popular: [String] = ["USD", "VND", "EUR", "GBP", "JPY", "CNY", "SGD", "AUD", "CAD", "INR", "KRW"]

    static func allCodes() -> [String] {
        all.map { $0.code }
    }
}

struct CurrencyPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCurrency: String
    @State private var searchText: String = ""

    private var filteredCurrencies: [CurrencyData] {
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            return CurrencyList.all
        }
        return CurrencyList.all.filter { currency in
            currency.code.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private var popularSection: [CurrencyData] {
        CurrencyList.all.filter { CurrencyList.popular.contains($0.code) }
    }

    var body: some View {
        NavigationStack {
            List {
                if searchText.isEmpty {
                    Section("Popular") {
                        ForEach(popularSection) { currency in
                            currencyRow(currency)
                        }
                    }
                }

                Section(searchText.isEmpty ? "All currencies" : "Results") {
                    ForEach(filteredCurrencies) { currency in
                        currencyRow(currency)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search currency")
            .navigationTitle("Select Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func currencyRow(_ currency: CurrencyData) -> some View {
        Button(action: {
            selectedCurrency = currency.code
            dismiss()
        }) {
            HStack(spacing: 12) {
                Text(currency.code)
                    .font(.body.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                if selectedCurrency == currency.code {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundColor(AppTheme.primary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct CurrencyPickerView_Previews: PreviewProvider {
    static var previews: some View {
        CurrencyPickerView(selectedCurrency: .constant("USD"))
    }
}
