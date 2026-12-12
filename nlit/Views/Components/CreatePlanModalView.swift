import SwiftUI

enum CreatePlanField: Hashable {
    case assetType
    case assetName
    case cycle
    case cycleAmount
}

let ASSET_OPTIONS: [String: [String]] = [
    "METAL": ["Steel", "Iron", "Copper", "Aluminum", "Nickel", "Zinc", "Lead", "Tin", "Lithium", "Cobalt", "Titanium"],
    "PRECIOUS METAL": ["Gold", "Silver", "Platinum", "Palladium", "Rhodium"],
    "ENERGY": ["Crude Oil", "Brent Oil", "Natural Gas", "Coal", "Uranium", "Gasoline", "Diesel"],
    "AGRICULTURAL COMMODITY": ["Rice", "Wheat", "Corn", "Soybean", "Barley", "Oats", "Sugar", "Coffee", "Cocoa", "Cotton", "Rubber", "PalmOil", "Pepper", "Cashew", "Tea"],
    "COMMON STOCK": ["AAPL", "AMZN", "MSFT", "GOOGL", "NVDA", "META", "TSLA", "BRK.B", "JPM"],
    "PREFERRED STOCK": ["JPM-PC", "JPM-PD", "JPM-PL", "BAC-PL", "WFC-PL", "USB-PH", "C-PN"],
    "ETF": ["Equity ETF", "Index ETF", "Bond ETF", "Commodity ETF", "Gold ETF", "Crypto ETF", "Sector ETF"],
    "FUND": ["Mutual Fund", "Index Fund", "Money Market Fund", "Pension Fund", "Hedge Fund"],
    "BOND": ["Government Bond", "Corporate Bond", "Municipal Bond", "Treasury Bond", "Savings Bond"],
    "BANK DEPOSIT": ["Savings Account", "Term Deposit", "Fixed Deposit", "Certificate Of Deposit"],
    "CASH": ["Cash"],
    "CURRENCY": ["USD", "EUR", "VND", "GBP", "JPY", "CNY", "CHF", "AUD", "CAD", "SGD", "HKD", "KRW", "THB", "INR", "MYR", "IDR", "PHP", "NZD", "AED", "SAR", "TRY"],
    "CRYPTOCURRENCY": ["BTC", "ETH", "BNB", "SOL", "XRP", "ADA", "DOGE", "TRX", "TON", "AVAX", "DOT", "LINK", "LTC", "BCH", "SUI", "SHIB", "USDT", "USDC", "DAI", "Other Crypto"],
    "REAL ESTATE": ["Residential Property", "Apartment", "House", "Commercial Property", "Office", "Retail Property", "Industrial Property", "Rental Property", "Warehouse", "Hotel"],
    "LAND": ["Residential Land", "Agricultural Land", "Commercial Land", "Industrial Land", "Forest Land", "Development Land"],
    "VEHICLE": ["Car", "Motorcycle", "Truck", "Bus", "Boat", "Aircraft"],
    "COLLECTIBLE": ["Art", "Antique", "Watch", "Jewelry", "Wine", "RareCoins", "Trading Cards", "Stamp", "Furniture"],
    "PRIVATE INVESTMENT": ["Private Equity", "Venture Capital", "Startup Investment", "Business Ownership", "Partnership"],
    "DERIVATIVE": ["Option", "Future", "Forward", "Warrant", "Swap"],
    "INSURANCE": ["Life Insurance", "Investment Linked Insurance"],
    "OTHER": ["Other"]
]

enum AssetLabels {
    private static let translations: [String: [String: String]] = [
        "es": [
            "METAL": "Metal", "PRECIOUS METAL": "Metal precioso", "ENERGY": "Energía",
            "AGRICULTURAL COMMODITY": "Producto agrícola", "COMMON STOCK": "Acciones ordinarias",
            "PREFERRED STOCK": "Acciones preferentes", "FUND": "Fondo",
            "BOND": "Bono", "BANK DEPOSIT": "Depósito bancario", "CASH": "Efectivo",
            "CURRENCY": "Moneda", "CRYPTOCURRENCY": "Criptomoneda", "REAL ESTATE": "Bienes raíces",
            "LAND": "Terreno", "VEHICLE": "Vehículo", "COLLECTIBLE": "Coleccionable",
            "PRIVATE INVESTMENT": "Inversión privada", "DERIVATIVE": "Derivado", "INSURANCE": "Seguro",
            "OTHER": "Otro", "Other": "Otro", "Gold": "Oro", "Silver": "Plata", "Platinum": "Platino",
            "Palladium": "Paladio", "Rhodium": "Rodio", "Crude Oil": "Petróleo crudo",
            "Natural Gas": "Gas natural", "Coal": "Carbón", "Uranium": "Uranio",
            "Gasoline": "Gasolina", "Diesel": "Diésel", "Cash": "Efectivo",
            "Other Crypto": "Otra criptomoneda"
        ],
        "fr": [
            "METAL": "Métal", "PRECIOUS METAL": "Métal précieux", "ENERGY": "Énergie",
            "AGRICULTURAL COMMODITY": "Produit agricole", "COMMON STOCK": "Actions ordinaires",
            "PREFERRED STOCK": "Actions privilégiées", "FUND": "Fonds",
            "BOND": "Obligation", "BANK DEPOSIT": "Dépôt bancaire", "CASH": "Espèces",
            "CURRENCY": "Devise", "CRYPTOCURRENCY": "Cryptomonnaie", "REAL ESTATE": "Immobilier",
            "LAND": "Terrain", "VEHICLE": "Véhicule", "COLLECTIBLE": "Objet de collection",
            "PRIVATE INVESTMENT": "Investissement privé", "DERIVATIVE": "Produit dérivé",
            "INSURANCE": "Assurance", "OTHER": "Autre", "Other": "Autre", "Gold": "Or", "Silver": "Argent",
            "Platinum": "Platine", "Palladium": "Palladium", "Rhodium": "Rhodium",
            "Crude Oil": "Pétrole brut", "Natural Gas": "Gaz naturel", "Coal": "Charbon",
            "Uranium": "Uranium", "Gasoline": "Essence", "Cash": "Espèces",
            "Other Crypto": "Autre cryptomonnaie"
        ],
        "de": [
            "METAL": "Metall", "PRECIOUS METAL": "Edelmetall", "ENERGY": "Energie",
            "AGRICULTURAL COMMODITY": "Agrarrohstoff", "COMMON STOCK": "Stammaktien",
            "PREFERRED STOCK": "Vorzugsaktien", "FUND": "Fonds",
            "BOND": "Anleihe", "BANK DEPOSIT": "Bankeinlage", "CASH": "Bargeld",
            "CURRENCY": "Währung", "CRYPTOCURRENCY": "Kryptowährung", "REAL ESTATE": "Immobilie",
            "LAND": "Grundstück", "VEHICLE": "Fahrzeug", "COLLECTIBLE": "Sammlerstück",
            "PRIVATE INVESTMENT": "Privatinvestition", "DERIVATIVE": "Derivat",
            "INSURANCE": "Versicherung", "OTHER": "Sonstiges", "Other": "Sonstiges", "Gold": "Gold",
            "Silver": "Silber", "Platinum": "Platin", "Palladium": "Palladium",
            "Rhodium": "Rhodium", "Crude Oil": "Rohöl", "Natural Gas": "Erdgas",
            "Coal": "Kohle", "Uranium": "Uran", "Gasoline": "Benzin", "Cash": "Bargeld",
            "Other Crypto": "Andere Kryptowährung"
        ],
        "ko": [
            "METAL": "금속", "PRECIOUS METAL": "귀금속", "ENERGY": "에너지",
            "AGRICULTURAL COMMODITY": "농산물", "COMMON STOCK": "보통주", "PREFERRED STOCK": "우선주",
            "FUND": "펀드",
            "BOND": "채권", "BANK DEPOSIT": "은행 예금", "CASH": "현금",
            "CURRENCY": "통화", "CRYPTOCURRENCY": "암호화폐", "REAL ESTATE": "부동산",
            "LAND": "토지", "VEHICLE": "차량", "COLLECTIBLE": "수집품",
            "PRIVATE INVESTMENT": "사모 투자", "DERIVATIVE": "파생상품",
            "INSURANCE": "보험", "OTHER": "기타", "Other": "기타", "Gold": "금", "Silver": "은",
            "Platinum": "백금", "Palladium": "팔라듐", "Rhodium": "로듐",
            "Crude Oil": "원유", "Natural Gas": "천연가스", "Coal": "석탄",
            "Uranium": "우라늄", "Gasoline": "휘발유", "Cash": "현금",
            "Other Crypto": "기타 암호화폐"
        ],
        "ja": [
            "METAL": "金属", "PRECIOUS METAL": "貴金属", "ENERGY": "エネルギー",
            "AGRICULTURAL COMMODITY": "農産物", "COMMON STOCK": "普通株", "PREFERRED STOCK": "優先株",
            "FUND": "ファンド",
            "BOND": "債券", "BANK DEPOSIT": "銀行預金", "CASH": "現金",
            "CURRENCY": "通貨", "CRYPTOCURRENCY": "暗号資産", "REAL ESTATE": "不動産",
            "LAND": "土地", "VEHICLE": "車両", "COLLECTIBLE": "収集品",
            "PRIVATE INVESTMENT": "プライベート投資", "DERIVATIVE": "デリバティブ",
            "INSURANCE": "保険", "OTHER": "その他", "Other": "その他", "Gold": "金", "Silver": "銀",
            "Platinum": "プラチナ", "Palladium": "パラジウム", "Rhodium": "ロジウム",
            "Crude Oil": "原油", "Natural Gas": "天然ガス", "Coal": "石炭",
            "Uranium": "ウラン", "Gasoline": "ガソリン", "Cash": "現金",
            "Other Crypto": "その他の暗号資産"
        ],
        "zh": [
            "METAL": "金属", "PRECIOUS METAL": "贵金属", "ENERGY": "能源",
            "AGRICULTURAL COMMODITY": "农产品", "COMMON STOCK": "普通股", "PREFERRED STOCK": "优先股",
            "FUND": "基金",
            "BOND": "债券", "BANK DEPOSIT": "银行存款", "CASH": "现金",
            "CURRENCY": "货币", "CRYPTOCURRENCY": "加密货币", "REAL ESTATE": "房地产",
            "LAND": "土地", "VEHICLE": "车辆", "COLLECTIBLE": "收藏品",
            "PRIVATE INVESTMENT": "私人投资", "DERIVATIVE": "衍生品", "INSURANCE": "保险",
            "OTHER": "其他", "Other": "其他", "Gold": "黄金", "Silver": "白银", "Platinum": "铂金",
            "Palladium": "钯", "Rhodium": "铑", "Crude Oil": "原油",
            "Natural Gas": "天然气", "Coal": "煤炭", "Uranium": "铀", "Gasoline": "汽油",
            "Cash": "现金", "Other Crypto": "其他加密货币"
        ],
        "vi": [
            "METAL": "Kim loại", "PRECIOUS METAL": "Kim loại quý", "ENERGY": "Năng lượng",
            "AGRICULTURAL COMMODITY": "Hàng hóa nông sản", "COMMON STOCK": "Cổ phiếu phổ thông",
            "PREFERRED STOCK": "Cổ phiếu ưu đãi", "FUND": "Quỹ",
            "BOND": "Trái phiếu", "BANK DEPOSIT": "Tiền gửi ngân hàng", "CASH": "Tiền mặt",
            "CURRENCY": "Tiền tệ", "CRYPTOCURRENCY": "Tiền mã hóa", "REAL ESTATE": "Bất động sản",
            "LAND": "Đất đai", "VEHICLE": "Phương tiện", "COLLECTIBLE": "Đồ sưu tầm",
            "PRIVATE INVESTMENT": "Đầu tư tư nhân", "DERIVATIVE": "Phái sinh",
            "INSURANCE": "Bảo hiểm", "OTHER": "Khác", "Other": "Khác", "Gold": "Vàng", "Silver": "Bạc",
            "Platinum": "Bạch kim", "Palladium": "Palađi", "Rhodium": "Rôđi",
            "Crude Oil": "Dầu thô", "Natural Gas": "Khí tự nhiên", "Coal": "Than đá",
            "Uranium": "Urani", "Gasoline": "Xăng", "Cash": "Tiền mặt",
            "Other Crypto": "Tiền mã hóa khác"
        ],
        "pt": [
            "METAL": "Metal", "PRECIOUS METAL": "Metal precioso", "ENERGY": "Energia",
            "AGRICULTURAL COMMODITY": "Produto agrícola", "COMMON STOCK": "Ações ordinárias",
            "PREFERRED STOCK": "Ações preferenciais", "FUND": "Fundo",
            "BOND": "Título", "BANK DEPOSIT": "Depósito bancário", "CASH": "Dinheiro",
            "CURRENCY": "Moeda", "CRYPTOCURRENCY": "Criptomoeda", "REAL ESTATE": "Imóveis",
            "LAND": "Terreno", "VEHICLE": "Veículo", "COLLECTIBLE": "Item colecionável",
            "PRIVATE INVESTMENT": "Investimento privado", "DERIVATIVE": "Derivativo",
            "INSURANCE": "Seguro", "OTHER": "Outro", "Other": "Outro", "Gold": "Ouro", "Silver": "Prata",
            "Platinum": "Platina", "Palladium": "Paládio", "Rhodium": "Ródio",
            "Crude Oil": "Petróleo bruto", "Natural Gas": "Gás natural", "Coal": "Carvão",
            "Uranium": "Urânio", "Gasoline": "Gasolina", "Cash": "Dinheiro",
            "Other Crypto": "Outra criptomoeda"
        ],
        "it": [
            "METAL": "Metallo", "PRECIOUS METAL": "Metallo prezioso", "ENERGY": "Energia",
            "AGRICULTURAL COMMODITY": "Prodotto agricolo", "COMMON STOCK": "Azioni ordinarie",
            "PREFERRED STOCK": "Azioni privilegiate", "FUND": "Fondo",
            "BOND": "Obbligazione", "BANK DEPOSIT": "Deposito bancario", "CASH": "Contanti",
            "CURRENCY": "Valuta", "CRYPTOCURRENCY": "Criptovaluta", "REAL ESTATE": "Immobili",
            "LAND": "Terreno", "VEHICLE": "Veicolo", "COLLECTIBLE": "Oggetto da collezione",
            "PRIVATE INVESTMENT": "Investimento privato", "DERIVATIVE": "Derivato",
            "INSURANCE": "Assicurazione", "OTHER": "Altro", "Other": "Altro", "Gold": "Oro", "Silver": "Argento",
            "Platinum": "Platino", "Palladium": "Palladio", "Rhodium": "Rodio",
            "Crude Oil": "Petrolio greggio", "Natural Gas": "Gas naturale", "Coal": "Carbone",
            "Uranium": "Uranio", "Gasoline": "Benzina", "Cash": "Contanti",
            "Other Crypto": "Altra criptovaluta"
        ],
        "ru": [
            "METAL": "Металл", "PRECIOUS METAL": "Драгоценный металл", "ENERGY": "Энергетика",
            "AGRICULTURAL COMMODITY": "Сельскохозяйственный товар",
            "COMMON STOCK": "Обыкновенные акции", "PREFERRED STOCK": "Привилегированные акции",
            "FUND": "Фонд",
            "BOND": "Облигация", "BANK DEPOSIT": "Банковский вклад", "CASH": "Наличные",
            "CURRENCY": "Валюта", "CRYPTOCURRENCY": "Криптовалюта", "REAL ESTATE": "Недвижимость",
            "LAND": "Земельный участок", "VEHICLE": "Транспортное средство",
            "COLLECTIBLE": "Предмет коллекционирования", "PRIVATE INVESTMENT": "Частная инвестиция",
            "DERIVATIVE": "Производный инструмент", "INSURANCE": "Страхование", "OTHER": "Другое", "Other": "Другое",
            "Gold": "Золото", "Silver": "Серебро", "Platinum": "Платина",
            "Palladium": "Палладий", "Rhodium": "Родий", "Crude Oil": "Сырая нефть",
            "Natural Gas": "Природный газ", "Coal": "Уголь", "Uranium": "Уран",
            "Gasoline": "Бензин", "Cash": "Наличные", "Other Crypto": "Другая криптовалюта"
        ],
        "hi": [
            "METAL": "धातु", "PRECIOUS METAL": "कीमती धातु", "ENERGY": "ऊर्जा",
            "AGRICULTURAL COMMODITY": "कृषि वस्तु", "COMMON STOCK": "साधारण शेयर",
            "PREFERRED STOCK": "वरीयता शेयर", "FUND": "फंड",
            "BOND": "बॉन्ड", "BANK DEPOSIT": "बैंक जमा", "CASH": "नकद",
            "CURRENCY": "मुद्रा", "CRYPTOCURRENCY": "क्रिप्टोकरेंसी", "REAL ESTATE": "अचल संपत्ति",
            "LAND": "भूमि", "VEHICLE": "वाहन", "COLLECTIBLE": "संग्रहणीय वस्तु",
            "PRIVATE INVESTMENT": "निजी निवेश", "DERIVATIVE": "डेरिवेटिव", "INSURANCE": "बीमा",
            "OTHER": "अन्य", "Other": "अन्य", "Gold": "सोना", "Silver": "चांदी", "Platinum": "प्लैटिनम",
            "Palladium": "पैलेडियम", "Rhodium": "रोडियम", "Crude Oil": "कच्चा तेल",
            "Natural Gas": "प्राकृतिक गैस", "Coal": "कोयला", "Uranium": "यूरेनियम",
            "Gasoline": "पेट्रोल", "Cash": "नकद", "Other Crypto": "अन्य क्रिप्टोकरेंसी"
        ]
    ]

    static func label(for value: String, locale: String) -> String {
        translations[locale]?[value] ?? value
    }

    /// Translates asset type only if it is a known (non-custom) type.
    static func translateAssetType(_ assetType: String, locale: String) -> String {
        let normalized = assetType.uppercased()
        return ASSET_OPTIONS[normalized] != nil ? (translations[locale]?[normalized] ?? assetType) : assetType
    }

    /// Translates asset name only if it is a known (non-custom) name for its type.
    static func translateAssetName(assetType: String, assetName: String, locale: String) -> String {
        let normalized = assetType.uppercased()
        guard let knownNames = ASSET_OPTIONS[normalized], knownNames.contains(assetName) else { return assetName }
        return translations[locale]?[assetName] ?? assetName
    }
}

private struct QuantityUnitOption: Identifiable {
    let value: String

    var id: String { value }
}

enum QuantityUnitLabels {
    private static let codes = [
        "g", "kg", "oz", "toz", "share", "BTC", "ETH", "SOL", "m2", "ha", "unit", "piece",
        "USD", "EUR", "VND", "GBP", "JPY", "CNY", "CHF", "AUD", "CAD"
    ]

    private static let translations: [String: [String]] = [
        "en": ["Gram (g)", "Kilogram (kg)", "Ounce (oz)", "Troy ounce (toz)", "Share", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Square meter (m²)", "Hectare (ha)", "Unit", "Piece", "US Dollar ($)", "Euro (€)", "Vietnamese Dong (₫)", "British Pound (£)", "Japanese Yen (¥)", "Chinese Yuan (¥)", "Swiss Franc", "Australian Dollar ($)", "Canadian Dollar ($)"],
        "es": ["Gramo (g)", "Kilogramo (kg)", "Onza (oz)", "Onza troy (toz)", "Acción", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Metro cuadrado (m²)", "Hectárea (ha)", "Unidad", "Pieza", "Dólar estadounidense ($)", "Euro (€)", "Dong vietnamita (₫)", "Libra esterlina (£)", "Yen japonés (¥)", "Yuan chino (¥)", "Franco suizo", "Dólar australiano ($)", "Dólar canadiense ($)"],
        "fr": ["Gramme (g)", "Kilogramme (kg)", "Once (oz)", "Once troy (toz)", "Action", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Mètre carré (m²)", "Hectare (ha)", "Unité", "Pièce", "Dollar américain ($)", "Euro (€)", "Dong vietnamien (₫)", "Livre sterling (£)", "Yen japonais (¥)", "Yuan chinois (¥)", "Franc suisse", "Dollar australien ($)", "Dollar canadien ($)"],
        "de": ["Gramm (g)", "Kilogramm (kg)", "Unze (oz)", "Feinunze (toz)", "Aktie", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Quadratmeter (m²)", "Hektar (ha)", "Einheit", "Stück", "US-Dollar ($)", "Euro (€)", "Vietnamesischer Dong (₫)", "Britisches Pfund (£)", "Japanischer Yen (¥)", "Chinesischer Yuan (¥)", "Schweizer Franken", "Australischer Dollar ($)", "Kanadischer Dollar ($)"],
        "ko": ["그램 (g)", "킬로그램 (kg)", "온스 (oz)", "트로이 온스 (toz)", "주", "비트코인 (BTC)", "이더리움 (ETH)", "솔라나 (SOL)", "제곱미터 (m²)", "헥타르 (ha)", "단위", "개", "미국 달러 ($)", "유로 (€)", "베트남 동 (₫)", "영국 파운드 (£)", "일본 엔 (¥)", "중국 위안 (¥)", "스위스 프랑", "호주 달러 ($)", "캐나다 달러 ($)"],
        "ja": ["グラム (g)", "キログラム (kg)", "オンス (oz)", "トロイオンス (toz)", "株", "ビットコイン (BTC)", "イーサリアム (ETH)", "ソラナ (SOL)", "平方メートル (m²)", "ヘクタール (ha)", "ユニット", "個", "米ドル ($)", "ユーロ (€)", "ベトナムドン (₫)", "英ポンド (£)", "日本円 (¥)", "中国人民元 (¥)", "スイスフラン", "豪ドル ($)", "カナダドル ($)"],
        "zh": ["克 (g)", "千克 (kg)", "盎司 (oz)", "金衡盎司 (toz)", "股", "比特币 (BTC)", "以太坊 (ETH)", "索拉纳 (SOL)", "平方米 (m²)", "公顷 (ha)", "单位", "件", "美元 ($)", "欧元 (€)", "越南盾 (₫)", "英镑 (£)", "日元 (¥)", "人民币 (¥)", "瑞士法郎", "澳大利亚元 ($)", "加拿大元 ($)"],
        "vi": ["Gam (g)", "Kilôgam (kg)", "Aoxơ (oz)", "Aoxơ troy (toz)", "Cổ phiếu", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Mét vuông (m²)", "Hécta (ha)", "Đơn vị", "Cái", "Đô la Mỹ ($)", "Euro (€)", "Đồng Việt Nam (₫)", "Bảng Anh (£)", "Yên Nhật (¥)", "Nhân dân tệ (¥)", "Franc Thụy Sĩ", "Đô la Úc ($)", "Đô la Canada ($)"],
        "hi": ["ग्राम (g)", "किलोग्राम (kg)", "औंस (oz)", "ट्रॉय औंस (toz)", "शेयर", "बिटकॉइन (BTC)", "एथेरियम (ETH)", "सोलाना (SOL)", "वर्ग मीटर (m²)", "हेक्टेयर (ha)", "इकाई", "टुकड़ा", "अमेरिकी डॉलर ($)", "यूरो (€)", "वियतनामी डोंग (₫)", "ब्रिटिश पाउंड (£)", "जापानी येन (¥)", "चीनी युआन (¥)", "स्विस फ़्रैंक", "ऑस्ट्रेलियाई डॉलर ($)", "कनाडाई डॉलर ($)"],
        "pt": ["Grama (g)", "Quilograma (kg)", "Onça (oz)", "Onça troy (toz)", "Ação", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Metro quadrado (m²)", "Hectare (ha)", "Unidade", "Peça", "Dólar americano ($)", "Euro (€)", "Dong vietnamita (₫)", "Libra esterlina (£)", "Iene japonês (¥)", "Yuan chinês (¥)", "Franco suíço", "Dólar australiano ($)", "Dólar canadense ($)"],
        "it": ["Grammo (g)", "Chilogrammo (kg)", "Oncia (oz)", "Oncia troy (toz)", "Azione", "Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)", "Metro quadrato (m²)", "Ettaro (ha)", "Unità", "Pezzo", "Dollaro statunitense ($)", "Euro (€)", "Dong vietnamita (₫)", "Sterlina britannica (£)", "Yen giapponese (¥)", "Yuan cinese (¥)", "Franco svizzero", "Dollaro australiano ($)", "Dollaro canadese ($)"],
        "ru": ["Грамм (г)", "Килограмм (кг)", "Унция (oz)", "Тройская унция (toz)", "Акция", "Биткоин (BTC)", "Эфириум (ETH)", "Солана (SOL)", "Квадратный метр (м²)", "Гектар (га)", "Единица", "Штука", "Доллар США ($)", "Евро (€)", "Вьетнамский донг (₫)", "Британский фунт (£)", "Японская иена (¥)", "Китайский юань (¥)", "Швейцарский франк", "Австралийский доллар ($)", "Канадский доллар ($)"]
    ]

    static func label(for code: String, locale: String) -> String {
        guard let index = codes.firstIndex(of: code) else { return code }
        return translations[locale]?[index] ?? translations["en"]?[index] ?? code
    }
}

struct CreatePlanModalView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Binding var isPresented: Bool
    private let editingPlan: Plan?
    var onCreated: (() -> Void)? = nil
    
    @State private var assetType: String = ""
    @State private var assetName: String = ""
    @State private var cycleText: String = ""
    @State private var cycleUnit: String = "Month"
    @State private var cycleAmountText: String = ""
    @State private var quantityUnit: String = "unit"
    @State private var cycleCurrency: String = "USD"
    
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showCurrencyPicker: Bool = false
    @State private var showCustomAssetType: Bool = false
    @State private var showCustomAssetName: Bool = false
    @State private var customAssetType: String = ""
    @State private var customAssetName: String = ""
    @State private var previousAssetType: String = ""
    @State private var previousAssetName: String = ""
    @State private var showReauthentication: Bool = false
    @FocusState private var focusedField: CreatePlanField?
    
    private let cycleUnits = ["Week", "Month", "Year"]
    private let quantityUnits = [
        QuantityUnitOption(value: "g"),
        QuantityUnitOption(value: "kg"),
        QuantityUnitOption(value: "oz"),
        QuantityUnitOption(value: "toz"),
        QuantityUnitOption(value: "share"),
        QuantityUnitOption(value: "BTC"),
        QuantityUnitOption(value: "ETH"),
        QuantityUnitOption(value: "SOL"),
        QuantityUnitOption(value: "m2"),
        QuantityUnitOption(value: "ha"),
        QuantityUnitOption(value: "unit"),
        QuantityUnitOption(value: "piece"),
        QuantityUnitOption(value: "USD"),
        QuantityUnitOption(value: "EUR"),
        QuantityUnitOption(value: "VND"),
        QuantityUnitOption(value: "GBP"),
        QuantityUnitOption(value: "JPY"),
        QuantityUnitOption(value: "CNY"),
        QuantityUnitOption(value: "CHF"),
        QuantityUnitOption(value: "AUD"),
        QuantityUnitOption(value: "CAD")
    ]

    init(isPresented: Binding<Bool>, editingPlan: Plan? = nil, onCreated: (() -> Void)? = nil) {
        self._isPresented = isPresented
        self.editingPlan = editingPlan
        self.onCreated = onCreated
        let rawInitialAssetType = editingPlan?.assetType.uppercased() ?? "CRYPTOCURRENCY"
        let initialAssetType: String
        if rawInitialAssetType == "CRYPTO" {
            initialAssetType = "CRYPTOCURRENCY"
        } else if rawInitialAssetType == "STOCKS" {
            initialAssetType = "STOCK"
        } else {
            initialAssetType = rawInitialAssetType
        }
        self._assetType = State(initialValue: ASSET_OPTIONS[initialAssetType] == nil ? (editingPlan?.assetType ?? "") : initialAssetType)
        self._assetName = State(initialValue: editingPlan?.assetName ?? "BTC")
        self._cycleText = State(initialValue: editingPlan.map { String($0.cycle) } ?? "54")
        self._cycleUnit = State(initialValue: editingPlan.map { $0.cycleUnit.capitalized } ?? "Week")
        self._cycleAmountText = State(initialValue: editingPlan.map { String($0.cycleAmount) } ?? "100")
        self._quantityUnit = State(initialValue: editingPlan?.quantityUnit ?? "unit")
        self._cycleCurrency = State(initialValue: editingPlan?.cycleCurrency ?? "USD")
    }

    private var isEditing: Bool {
        editingPlan != nil
    }
    
    private var cycleValue: Int {
        Int(cycleText.trimmingCharacters(in: .whitespaces)) ?? 0
    }
    
    private var cycleAmountValue: Int {
        Int(cycleAmountText.trimmingCharacters(in: .whitespaces)) ?? 0
    }
    
    private var isFormValid: Bool {
        let trimmedAssetType = assetType.trimmingCharacters(in: .whitespaces)
        let trimmedAssetName = assetName.trimmingCharacters(in: .whitespaces)
        let trimmedCycle = cycleText.trimmingCharacters(in: .whitespaces)
        let trimmedCycleAmount = cycleAmountText.trimmingCharacters(in: .whitespaces)
        
        return !trimmedAssetType.isEmpty &&
               !trimmedAssetName.isEmpty &&
               !trimmedCycle.isEmpty &&
               !trimmedCycleAmount.isEmpty &&
               cycleValue > 0 &&
               cycleAmountValue > 0 &&
               !cycleUnit.isEmpty &&
               !cycleCurrency.isEmpty
    }
    
    private var hasChanges: Bool {
        guard let editingPlan else { return true }
        let trimmedAssetType = assetType.trimmingCharacters(in: .whitespaces)
        let trimmedAssetName = assetName.trimmingCharacters(in: .whitespaces)
        let trimmedCycleUnit = cycleUnit.trimmingCharacters(in: .whitespaces).lowercased()
        let trimmedCycleCurrency = cycleCurrency.trimmingCharacters(in: .whitespaces).uppercased()
        
        return trimmedAssetType != editingPlan.assetType ||
               trimmedAssetName != editingPlan.assetName ||
               cycleValue != editingPlan.cycle ||
               trimmedCycleUnit != editingPlan.cycleUnit.lowercased() ||
               cycleAmountValue != editingPlan.cycleAmount ||
               quantityUnit != editingPlan.quantityUnit ||
               trimmedCycleCurrency != editingPlan.cycleCurrency.uppercased()
    }
    
    private var canSubmit: Bool {
        isFormValid && hasChanges
    }
    
    private var totalTargetAmount: Int {
        cycleValue * cycleAmountValue
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Plan Info") {
                    HStack {
                        Text("Asset type")
                        Spacer()
                        Picker("", selection: $assetType) {
                            Text("Custom asset type...").tag("__CUSTOM_ASSET_TYPE__")
                            if ASSET_OPTIONS[assetType] == nil && !assetType.isEmpty {
                                Text(assetType).tag(assetType)
                            }
                            ForEach(Array(ASSET_OPTIONS.keys.sorted()), id: \.self) { type in
                                Text(AssetLabels.label(for: type, locale: appState.appLocale.rawValue)).tag(type)
                            }
                        }
                        .pickerStyle(.menu)
                        .onChange(of: assetType) { oldValue, newValue in
                            if newValue == "__CUSTOM_ASSET_TYPE__" {
                                previousAssetType = oldValue
                                customAssetType = ""
                                showCustomAssetType = true
                            } else if ASSET_OPTIONS[newValue] != nil {
                                assetName = ASSET_OPTIONS[newValue]?.first ?? ""
                            }
                        }
                    }
                    
                    HStack {
                        Text("Asset name")
                        Spacer()
                        Picker("", selection: $assetName) {
                            Text("Custom asset name...").tag("__CUSTOM_ASSET_NAME__")
                            if let names = ASSET_OPTIONS[assetType], !names.isEmpty {
                                if !names.contains(assetName), !assetName.isEmpty {
                                    Text(assetName).tag(assetName)
                                }
                                ForEach(names, id: \.self) { name in
                                    Text(AssetLabels.label(for: name, locale: appState.appLocale.rawValue)).tag(name)
                                }
                            } else if !assetName.isEmpty {
                                Text(assetName).tag(assetName)
                            }
                        }
                        .pickerStyle(.menu)
                        .onChange(of: assetName) { oldValue, newValue in
                            if newValue == "__CUSTOM_ASSET_NAME__" {
                                previousAssetName = oldValue
                                customAssetName = ""
                                showCustomAssetName = true
                            }
                        }
                    }
                    
                    HStack {
                        Text("Cycle")
                        Spacer()
                        TextField("12", text: $cycleText)
                            .focused($focusedField, equals: .cycle)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Picker("", selection: $cycleUnit) {
                            ForEach(cycleUnits, id: \.self) { unit in
                                Text(LocalizedStringKey(unit)).tag(unit)
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                    }
                    
                    HStack {
                        Text("Cycle amount")
                        Spacer()
                        TextField("2500", text: $cycleAmountText)
                            .focused($focusedField, equals: .cycleAmount)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Button(action: {
                            showCurrencyPicker = true
                        }) {
                            HStack(spacing: 4) {
                                Text(cycleCurrency)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(AppTheme.textPrimary)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.secondary.opacity(0.08))
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    HStack {
                        Text("Quantity unit")
                        Spacer()
                        Picker("", selection: $quantityUnit) {
                            ForEach(quantityUnits) { unit in
                                Text(QuantityUnitLabels.label(for: unit.value, locale: appState.appLocale.rawValue))
                                    .tag(unit.value)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
                
                if let errorMessage = errorMessage {
                    Section {
                        AlertBanner(type: .error, message: errorMessage)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Plan" : "New Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                    } else {
                        Button("Save") {
                            handleSavePlan()
                        }
                        .disabled(!canSubmit)
                    }
                }
            }
            .alert("Custom asset type", isPresented: $showCustomAssetType) {
                TextField("Asset type", text: $customAssetType)
                Button("Cancel", role: .cancel) {
                    assetType = previousAssetType
                }
                Button("Save") {
                    let value = customAssetType.trimmingCharacters(in: .whitespaces)
                    if !value.isEmpty {
                        assetType = value
                        assetName = ""
                    } else {
                        assetType = previousAssetType
                    }
                }
            }
            .alert("Custom asset name", isPresented: $showCustomAssetName) {
                TextField("Asset name", text: $customAssetName)
                Button("Cancel", role: .cancel) {
                    assetName = previousAssetName
                }
                Button("Save") {
                    let value = customAssetName.trimmingCharacters(in: .whitespaces)
                    if !value.isEmpty {
                        assetName = value
                    }
                }
            }
            .sheet(isPresented: $showCurrencyPicker) {
                CurrencyPickerView(selectedCurrency: $cycleCurrency)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
            }
            .sheet(isPresented: $showReauthentication) {
                ReauthenticationView {
                    showReauthentication = false
                    Task {
                        handleSavePlan()
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
    }
    
    private func handleSavePlan() {
        guard isFormValid else { return }
        isLoading = true
        errorMessage = nil
        
        let userId = appState.currentUser?.id ?? UUID()
        
        Task {
            do {
                let savedPlan: Plan
                if let editingPlan {
                    let request = UpdatePlanRequest(
                        assetType: assetType.trimmingCharacters(in: .whitespaces),
                        assetName: assetName.trimmingCharacters(in: .whitespaces),
                        cycle: cycleValue,
                        cycleUnit: cycleUnit.lowercased(),
                        cycleAmount: cycleAmountValue,
                        quantityUnit: quantityUnit,
                        cycleCurrency: cycleCurrency.uppercased()
                    )
                    savedPlan = try await APIService.shared.request(
                        endpoint: .updatePlan(id: editingPlan.id),
                        body: request,
                        suppress401Notification: true
                    )
                } else {
                    let request = CreatePlanRequest(
                        userId: userId,
                        assetType: assetType.trimmingCharacters(in: .whitespaces),
                        assetName: assetName.trimmingCharacters(in: .whitespaces),
                        cycle: cycleValue,
                        cycleUnit: cycleUnit.lowercased(),
                        cycleAmount: cycleAmountValue,
                        quantityUnit: quantityUnit,
                        cycleCurrency: cycleCurrency.uppercased()
                    )
                    savedPlan = try await APIService.shared.request(
                        endpoint: .createPlan,
                        body: request,
                        suppress401Notification: true
                    )
                }
                await MainActor.run {
                    isLoading = false
                    isPresented = false
                    if isEditing {
                        appState.updateCachedPlan(savedPlan)
                        NotificationCenter.default.post(name: .planUpdateSuccess, object: savedPlan)
                    } else {
                        var plans = appState.cachedPlans
                        plans.append(savedPlan)
                        appState.updateCachedPlans(plans)
                    }
                    onCreated?()
                }
                await PushNotificationService.shared.promptForFirstPlanNotifications()
            } catch {
                await MainActor.run {
                    isLoading = false
                    if case AppError.unauthorized = error {
                        showReauthentication = true
                    } else {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
    
    private func formatCurrency(_ amount: Int, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let formatted = formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
        return "\(formatted) \(currency)"
    }
}

struct CreatePlanModalView_Previews: PreviewProvider {
    static var previews: some View {
        CreatePlanModalView(isPresented: .constant(true))
            .environmentObject(AppState.shared)
    }
}
