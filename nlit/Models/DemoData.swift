import Foundation

struct DemoData {
    static let plans: [Plan] = [
        Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "commodity",
            assetName: "Gold",
            cycle: 6,
            cycleUnit: "month",
            cycleAmount: 2500,
            quantityUnit: "oz",
            cycleCurrency: "USD",
            positionClosed: false,
            createdAt: Date().addingTimeInterval(-120 * 24 * 3600),
            updatedAt: Date()
        ),
        Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "crypto",
            assetName: "Bitcoin",
            cycle: 12,
            cycleUnit: "month",
            cycleAmount: 500,
            cycleCurrency: "USD",
            positionClosed: false,
            createdAt: Date().addingTimeInterval(-365 * 24 * 3600),
            updatedAt: Date()
        ),
        Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "stock",
            assetName: "Apple Inc.",
            cycle: 6,
            cycleUnit: "month",
            cycleAmount: 1000,
            quantityUnit: "share",
            cycleCurrency: "USD",
            positionClosed: false,
            createdAt: Date().addingTimeInterval(-180 * 24 * 3600),
            updatedAt: Date()
        ),
        Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "fund",
            assetName: "Vanguard S&P 500",
            cycle: 1,
            cycleUnit: "month",
            cycleAmount: 2000,
            cycleCurrency: "VND",
            positionClosed: true,
            createdAt: Date().addingTimeInterval(-730 * 24 * 3600),
            updatedAt: Date()
        ),
        Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "crypto",
            assetName: "Ethereum",
            cycle: 3,
            cycleUnit: "month",
            cycleAmount: 300,
            cycleCurrency: "USD",
            positionClosed: false,
            createdAt: Date().addingTimeInterval(-90 * 24 * 3600),
            updatedAt: Date()
        ),
        Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "stock",
            assetName: "Tesla Inc.",
            cycle: 1,
            cycleUnit: "week",
            cycleAmount: 500,
            quantityUnit: "share",
            cycleCurrency: "USD",
            positionClosed: false,
            createdAt: Date().addingTimeInterval(-60 * 24 * 3600),
            updatedAt: Date()
        )
    ]

    static let orders: [Order] = {
        let btcId = plans.first(where: { $0.assetName == "Bitcoin" })!.id
        let appleId = plans.first(where: { $0.assetName == "Apple Inc." })!.id
        let vanguardId = plans.first(where: { $0.assetName == "Vanguard S&P 500" })!.id
        let ethId = plans.first(where: { $0.assetName == "Ethereum" })!.id
        let teslaId = plans.first(where: { $0.assetName == "Tesla Inc." })!.id
        let goldId = plans.first(where: { $0.assetName == "Gold" })!.id

        return [
            Order(id: UUID(), userId: UUID(), planId: btcId, price: 45000, datetime: Date().addingTimeInterval(-30 * 24 * 3600), amount: 0.01, cost: 450),
            Order(id: UUID(), userId: UUID(), planId: btcId, price: 52000, datetime: Date().addingTimeInterval(-15 * 24 * 3600), amount: 0.01, cost: 520),
            Order(id: UUID(), userId: UUID(), planId: btcId, price: 48000, datetime: Date().addingTimeInterval(-7 * 24 * 3600), amount: 0.02, cost: 960),
            Order(id: UUID(), userId: UUID(), planId: appleId, price: 180, datetime: Date().addingTimeInterval(-20 * 24 * 3600), amount: 5, cost: 900),
            Order(id: UUID(), userId: UUID(), planId: appleId, price: 195, datetime: Date().addingTimeInterval(-10 * 24 * 3600), amount: 5, cost: 975),
            Order(id: UUID(), userId: UUID(), planId: vanguardId, price: 420, datetime: Date().addingTimeInterval(-60 * 24 * 3600), amount: 4.76, cost: 2000),
            Order(id: UUID(), userId: UUID(), planId: vanguardId, price: 445, datetime: Date().addingTimeInterval(-30 * 24 * 3600), amount: 4.49, cost: 2000),
            Order(id: UUID(), userId: UUID(), planId: ethId, price: 2800, datetime: Date().addingTimeInterval(-14 * 24 * 3600), amount: 0.1, cost: 280),
            Order(id: UUID(), userId: UUID(), planId: ethId, price: 3200, datetime: Date().addingTimeInterval(-3 * 24 * 3600), amount: 0.1, cost: 320),
            Order(id: UUID(), userId: UUID(), planId: teslaId, price: 240, datetime: Date().addingTimeInterval(-7 * 24 * 3600), amount: 2, cost: 480),
            Order(id: UUID(), userId: UUID(), planId: teslaId, price: 250, datetime: Date().addingTimeInterval(-2 * 24 * 3600), amount: 2, cost: 500),
            Order(id: UUID(), userId: UUID(), planId: teslaId, price: 235, datetime: Date().addingTimeInterval(-1 * 24 * 3600), amount: 2, cost: 470),
            Order(id: UUID(), userId: UUID(), planId: goldId, price: 2400, datetime: Date().addingTimeInterval(-45 * 24 * 3600), amount: 1, cost: 2400),
            Order(id: UUID(), userId: UUID(), planId: goldId, price: 2350, datetime: Date().addingTimeInterval(-20 * 24 * 3600), amount: 2, cost: 4700),
            Order(id: UUID(), userId: UUID(), planId: goldId, price: 2450, datetime: Date().addingTimeInterval(-5 * 24 * 3600), amount: 1, cost: 2450)
        ]
    }()
}
