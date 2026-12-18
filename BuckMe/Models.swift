import Foundation

enum TransactionKind: String, Codable, CaseIterable {
    case welcome
    case cashIn
    case deposit
    case withdrawal
    case savings
    case spending

    var title: String {
        switch self {
        case .welcome: return "Welcome bonus"
        case .cashIn: return "Cash received"
        case .deposit: return "ATM deposit"
        case .withdrawal: return "ATM withdrawal"
        case .savings: return "Buck Yourself"
        case .spending: return "Purchase"
        }
    }

    var systemImage: String {
        switch self {
        case .welcome: return "gift.fill"
        case .cashIn: return "banknote.fill"
        case .deposit: return "arrow.down.to.line"
        case .withdrawal: return "arrow.up.to.line"
        case .savings: return "lock.fill"
        case .spending: return "cart.fill"
        }
    }
}

struct BuckTransaction: Identifiable, Codable, Equatable {
    var id = UUID()
    var kind: TransactionKind
    var note: String
    /// Signed amount from the point of view of the account it touched most directly.
    var amount: Double
    var date = Date()
}

struct BuckTier: Identifiable, Equatable {
    var id: String { name }
    let name: String
    let savingsGoal: Double
    let checkingLimit: Double
    let perk: String

    static let all: [BuckTier] = [
        BuckTier(name: "Buckin' Broke", savingsGoal: 5_000, checkingLimit: 15_000, perk: "Welcome to BuckMe"),
        BuckTier(name: "BuckeDry", savingsGoal: 10_000, checkingLimit: 100_000, perk: "20% off RydeMe rides"),
        BuckTier(name: "BuckMe Gold", savingsGoal: 100_000, checkingLimit: 500_000, perk: "20% off garage purchases"),
        BuckTier(name: "BuckMe Premium", savingsGoal: 500_000, checkingLimit: 2_000_000, perk: "10% off liveries")
    ]
}

struct ATMPlace: Identifiable, Equatable {
    var id: String { name }
    let name: String
    let area: String
    let distance: String
    let isOpen24Hours: Bool

    static let leonida: [ATMPlace] = [
        ATMPlace(name: "Fleeca — Key Lento", area: "Mariana County", distance: "0.4 mi", isOpen24Hours: true),
        ATMPlace(name: "BuckMe ATM — Ocean Drive", area: "Vice Beach", distance: "1.2 mi", isOpen24Hours: true),
        ATMPlace(name: "Fleeca — Little Cuba", area: "Vice City", distance: "2.8 mi", isOpen24Hours: false),
        ATMPlace(name: "BuckMe ATM — Port VC", area: "Vice City Port", distance: "4.1 mi", isOpen24Hours: true),
        ATMPlace(name: "Fleeca — Mount Kalaga", area: "Leonida Keys", distance: "18.6 mi", isOpen24Hours: false)
    ]
}

extension Double {
    var buckMoney: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        return formatter.string(from: NSNumber(value: self)) ?? "$0"
    }
}
