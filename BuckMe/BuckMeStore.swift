import Foundation

final class BuckMeStore: ObservableObject {
    @Published var cash: Double { didSet { save() } }
    @Published var checking: Double { didSet { save() } }
    @Published var familySavings: Double { didSet { save() } }
    @Published var transactions: [BuckTransaction] { didSet { save() } }

    private let defaults = UserDefaults.standard
    private var isLoading = true

    private enum Keys {
        static let cash = "buckme.cash"
        static let checking = "buckme.checking"
        static let savings = "buckme.familySavings"
        static let transactions = "buckme.transactions"
        static let seeded = "buckme.seeded.v1"
    }

    init() {
        if defaults.bool(forKey: Keys.seeded) {
            cash = defaults.double(forKey: Keys.cash)
            checking = defaults.double(forKey: Keys.checking)
            familySavings = defaults.double(forKey: Keys.savings)
            if let data = defaults.data(forKey: Keys.transactions),
               let decoded = try? JSONDecoder().decode([BuckTransaction].self, from: data) {
                transactions = decoded
            } else {
                transactions = []
            }
        } else {
            // Just like the game: BuckMe starts you off with a $100 welcome credit.
            cash = 250
            checking = 100
            familySavings = 0
            transactions = [
                BuckTransaction(kind: .welcome, note: "Welcome to BuckMe", amount: 100)
            ]
            defaults.set(true, forKey: Keys.seeded)
        }
        isLoading = false
        save()
    }

    // MARK: - Tiers

    /// The tier you are working toward, based on Family Savings.
    var currentTier: BuckTier {
        BuckTier.all.first(where: { familySavings < $0.savingsGoal }) ?? BuckTier.all[BuckTier.all.count - 1]
    }

    var checkingLimit: Double { currentTier.checkingLimit }

    var savingsProgress: Double {
        guard currentTier.savingsGoal > 0 else { return 1 }
        return min(familySavings / currentTier.savingsGoal, 1)
    }

    var amountToNextGoal: Double {
        max(currentTier.savingsGoal - familySavings, 0)
    }

    // MARK: - Actions
    // Each returns an error message to show the user, or nil on success.

    func addCash(amount: Double, note: String) -> String? {
        guard amount > 0 else { return "Enter an amount above $0." }
        cash += amount
        record(.cashIn, note: note.isEmpty ? "Cash received" : note, amount: amount)
        return nil
    }

    func depositToChecking(amount: Double) -> String? {
        guard amount > 0 else { return "Enter an amount above $0." }
        guard amount <= cash else { return "You only have \(cash.buckMoney) in pocket cash." }
        guard checking + amount <= checkingLimit else {
            return "That would pass your \(checkingLimit.buckMoney) checking limit. Buck Yourself into Family Savings to raise it."
        }
        cash -= amount
        checking += amount
        record(.deposit, note: "Cash → Checking", amount: amount)
        return nil
    }

    func withdrawToCash(amount: Double) -> String? {
        guard amount > 0 else { return "Enter an amount above $0." }
        guard amount <= checking else { return "You only have \(checking.buckMoney) in checking." }
        checking -= amount
        cash += amount
        record(.withdrawal, note: "Checking → Cash", amount: amount)
        return nil
    }

    /// Move checking money into Family Savings. Like the game, it cannot come back out.
    func buckYourself(amount: Double) -> String? {
        guard amount > 0 else { return "Enter an amount above $0." }
        guard amount <= checking else { return "You only have \(checking.buckMoney) in checking." }
        checking -= amount
        familySavings += amount
        record(.savings, note: "Checking → Family Savings (locked)", amount: -amount)
        return nil
    }

    func spend(amount: Double, note: String) -> String? {
        guard amount > 0 else { return "Enter an amount above $0." }
        // BuckMe rule: purchases over $1,000 go through BuckMe, small ones can be cash.
        if amount > 1_000 {
            guard amount <= checking else {
                return "Purchases over $1,000 go through BuckMe, and checking only has \(checking.buckMoney)."
            }
            checking -= amount
        } else if amount <= cash {
            cash -= amount
        } else if amount <= checking {
            checking -= amount
        } else {
            return "Not enough cash or checking for that."
        }
        record(.spending, note: note.isEmpty ? "Purchase" : note, amount: -amount)
        return nil
    }

    func resetDemo() {
        cash = 250
        checking = 100
        familySavings = 0
        transactions = [BuckTransaction(kind: .welcome, note: "Welcome to BuckMe", amount: 100)]
    }

    // MARK: - Persistence

    private func record(_ kind: TransactionKind, note: String, amount: Double) {
        transactions.insert(BuckTransaction(kind: kind, note: note, amount: amount), at: 0)
    }

    private func save() {
        guard !isLoading else { return }
        defaults.set(cash, forKey: Keys.cash)
        defaults.set(checking, forKey: Keys.checking)
        defaults.set(familySavings, forKey: Keys.savings)
        if let data = try? JSONEncoder().encode(transactions) {
            defaults.set(data, forKey: Keys.transactions)
        }
    }
}
