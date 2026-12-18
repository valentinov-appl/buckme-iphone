import SwiftUI

extension Color {
    static let buckPurple = Color(red: 0.48, green: 0.16, blue: 0.95)
    static let buckPink = Color(red: 1.0, green: 0.25, blue: 0.65)
    static let buckGreen = Color(red: 0.25, green: 0.95, blue: 0.45)
    static let buckCard = Color(red: 0.10, green: 0.08, blue: 0.16)
}

enum MoneyAction: String, Identifiable {
    case addCash
    case deposit
    case withdraw
    case buckYourself
    case spend

    var id: String { rawValue }

    var title: String {
        switch self {
        case .addCash: return "Add Cash"
        case .deposit: return "ATM Deposit"
        case .withdraw: return "ATM Withdrawal"
        case .buckYourself: return "Buck Yourself"
        case .spend: return "Spend"
        }
    }

    var subtitle: String {
        switch self {
        case .addCash: return "Money you picked up goes into pocket cash."
        case .deposit: return "Move pocket cash into your BuckMe checking account."
        case .withdraw: return "Move checking money back into pocket cash."
        case .buckYourself: return "Move checking money into Family Savings."
        case .spend: return "Purchases over $1,000 go through BuckMe. Smaller ones use cash first."
        }
    }

    var buttonTitle: String {
        switch self {
        case .addCash: return "Add to Cash"
        case .deposit: return "Deposit"
        case .withdraw: return "Withdraw"
        case .buckYourself: return "Buck Yourself"
        case .spend: return "Pay"
        }
    }

    var systemImage: String {
        switch self {
        case .addCash: return "banknote.fill"
        case .deposit: return "arrow.down.to.line"
        case .withdraw: return "arrow.up.to.line"
        case .buckYourself: return "lock.fill"
        case .spend: return "cart.fill"
        }
    }

    var needsNote: Bool { self == .addCash || self == .spend }
}

struct ContentView: View {
    @EnvironmentObject private var store: BuckMeStore
    @State private var activeAction: MoneyAction?

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(activeAction: $activeAction)
            }
            .tabItem { Label("Home", systemImage: "house.fill") }

            NavigationStack {
                SavingsView(activeAction: $activeAction)
            }
            .tabItem { Label("Savings", systemImage: "lock.fill") }

            NavigationStack {
                ActivityView()
            }
            .tabItem { Label("Activity", systemImage: "list.bullet.rectangle.fill") }

            NavigationStack {
                ATMView()
            }
            .tabItem { Label("ATMs", systemImage: "mappin.and.ellipse") }
        }
        .tint(.buckPink)
        .sheet(item: $activeAction) { action in
            MoneyActionSheet(action: action)
                .environmentObject(store)
                .presentationDetents([.medium, .large])
        }
    }
}

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject private var store: BuckMeStore
    @Binding var activeAction: MoneyAction?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                balanceCard
                accounts
                quickActions
                savingsTeaser
                Text("Unofficial fan-made tracker. Not a real bank — your money stays wherever it already is.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(LinearGradient(colors: [.buckPurple, .buckPink], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 52, height: 52)
                Text("B")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("BuckMe")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                Text(store.currentTier.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.buckPink)
            }
            Spacer()
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 34))
                .foregroundStyle(.secondary)
        }
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("TOTAL BUCKS")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.75))
            Text((store.cash + store.checking + store.familySavings).buckMoney)
                .font(.system(size: 44, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("Checking limit \(store.checkingLimit.buckMoney) · \(store.currentTier.perk)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(colors: [.buckPurple, .buckPink], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var accounts: some View {
        VStack(spacing: 12) {
            AccountRow(title: "Pocket Cash", detail: "Lost if you're Wasted or Busted", amount: store.cash, color: .buckGreen, systemImage: "banknote.fill")
            AccountRow(title: "Checking", detail: "Safe in BuckMe · limit \(store.checkingLimit.buckMoney)", amount: store.checking, color: .buckPurple, systemImage: "building.columns.fill")
            AccountRow(title: "Family Savings", detail: "Locked. No take-backs.", amount: store.familySavings, color: .buckPink, systemImage: "lock.fill")
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick actions")
                .font(.title3.weight(.bold))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach([MoneyAction.addCash, .deposit, .withdraw, .spend], id: \.id) { action in
                    Button {
                        activeAction = action
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: action.systemImage)
                                .font(.title2)
                                .foregroundStyle(.buckPink)
                            Text(action.title)
                                .font(.headline)
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.buckCard, in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                }
            }
            Button {
                activeAction = .buckYourself
            } label: {
                Label("Buck Yourself into Family Savings", systemImage: "lock.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(LinearGradient(colors: [.buckPurple, .buckPink], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 18))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
    }

    private var savingsTeaser: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Next savings goal")
                    .font(.headline)
                Spacer()
                Text(store.currentTier.savingsGoal.buckMoney)
                    .font(.headline)
                    .foregroundStyle(.buckPink)
            }
            ProgressView(value: store.savingsProgress)
                .tint(.buckPink)
            Text(store.amountToNextGoal > 0 ? "\(store.amountToNextGoal.buckMoney) to go" : "Goal reached. Premium life.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color.buckCard, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct AccountRow: View {
    let title: String
    let detail: String
    let amount: Double
    let color: Color
    let systemImage: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.16), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(amount.buckMoney)
                .font(.headline.monospacedDigit())
        }
        .padding()
        .background(Color.buckCard, in: RoundedRectangle(cornerRadius: 18))
    }
}

// MARK: - Savings

struct SavingsView: View {
    @EnvironmentObject private var store: BuckMeStore
    @Binding var activeAction: MoneyAction?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("FAMILY SAVINGS")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.75))
                    Text(store.familySavings.buckMoney)
                        .font(.system(size: 44, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    ProgressView(value: store.savingsProgress)
                        .tint(.white)
                    Text("\(store.amountToNextGoal.buckMoney) to \(store.currentTier.name) · \(store.currentTier.perk)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(
                    LinearGradient(colors: [.buckPink, .buckPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 24)
                )

                Button {
                    activeAction = .buckYourself
                } label: {
                    Label("Buck Yourself", systemImage: "lock.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.buckCard, in: RoundedRectangle(cornerRadius: 18))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                Text("Tiers")
                    .font(.title3.weight(.bold))

                ForEach(BuckTier.all) { tier in
                    let reached = store.familySavings >= tier.savingsGoal
                    HStack(spacing: 14) {
                        Image(systemName: reached ? "checkmark.seal.fill" : "seal")
                            .font(.title2)
                            .foregroundStyle(reached ? .buckGreen : .secondary)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(tier.name).font(.headline)
                            Text("Save \(tier.savingsGoal.buckMoney) · Checking limit \(tier.checkingLimit.buckMoney)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(tier.perk)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.buckPink)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.buckCard, in: RoundedRectangle(cornerRadius: 18))
                }

                Text("Like in Leonida, money moved into Family Savings cannot be withdrawn. Choose wisely.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Savings")
    }
}

// MARK: - Activity

struct ActivityView: View {
    @EnvironmentObject private var store: BuckMeStore
    @State private var showingReset = false

    var body: some View {
        List {
            if store.transactions.isEmpty {
                Text("No activity yet. Go make some bucks.")
                    .foregroundStyle(.secondary)
            }
            ForEach(store.transactions) { transaction in
                HStack(spacing: 14) {
                    Image(systemName: transaction.kind.systemImage)
                        .foregroundStyle(.buckPink)
                        .frame(width: 38, height: 38)
                        .background(Color.buckPink.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(transaction.kind.title).font(.headline)
                        Text(transaction.note).font(.caption).foregroundStyle(.secondary)
                        Text(transaction.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(transaction.amount >= 0 ? "+" : "−")\(abs(transaction.amount).buckMoney)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(transaction.amount >= 0 ? .buckGreen : .white)
                }
                .listRowBackground(Color.buckCard)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Activity")
        .toolbar {
            Button("Reset") { showingReset = true }
        }
        .confirmationDialog("Reset BuckMe?", isPresented: $showingReset, titleVisibility: .visible) {
            Button("Reset to $100 welcome bonus", role: .destructive) {
                store.resetDemo()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears your balances and activity on this iPhone.")
        }
    }
}

// MARK: - ATMs

struct ATMView: View {
    var body: some View {
        List {
            Section {
                ForEach(ATMPlace.leonida) { atm in
                    HStack(spacing: 14) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.buckPink)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(atm.name).font(.headline)
                            Text(atm.area).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(atm.distance).font(.subheadline.weight(.semibold))
                            Text(atm.isOpen24Hours ? "24 hours" : "Bank hours")
                                .font(.caption)
                                .foregroundStyle(atm.isOpen24Hours ? .buckGreen : .secondary)
                        }
                    }
                    .listRowBackground(Color.buckCard)
                }
            } header: {
                Text("Nearest ATMs in Leonida")
            } footer: {
                Text("Fictional locations for the vibe. Deposit pocket cash from the Home tab.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("ATM Finder")
    }
}

// MARK: - Money action sheet

struct MoneyActionSheet: View {
    @EnvironmentObject private var store: BuckMeStore
    @Environment(\.dismiss) private var dismiss
    let action: MoneyAction

    @State private var amountText = ""
    @State private var note = ""
    @State private var errorMessage: String?
    @FocusState private var amountFocused: Bool

    private var amount: Double {
        Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(action.subtitle)
                        .foregroundStyle(.secondary)
                    if action == .buckYourself {
                        Label("Family Savings cannot be withdrawn.", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }

                Section("Amount") {
                    HStack {
                        Text("$").foregroundStyle(.secondary)
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                            .focused($amountFocused)
                            .font(.title3.weight(.semibold))
                    }
                    HStack {
                        ForEach([50.0, 100.0, 500.0, 1_000.0], id: \.self) { preset in
                            Button(preset.buckMoney) {
                                amountText = String(Int(preset))
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }

                if action.needsNote {
                    Section("Note") {
                        TextField(action == .spend ? "What did you buy?" : "Where did it come from?", text: $note)
                    }
                }

                Section("Balances") {
                    LabeledContent("Pocket Cash", value: store.cash.buckMoney)
                    LabeledContent("Checking", value: store.checking.buckMoney)
                    LabeledContent("Family Savings", value: store.familySavings.buckMoney)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(action.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action.buttonTitle) { perform() }
                        .fontWeight(.bold)
                }
            }
            .onAppear { amountFocused = true }
        }
    }

    private func perform() {
        let result: String?
        switch action {
        case .addCash:
            result = store.addCash(amount: amount, note: note)
        case .deposit:
            result = store.depositToChecking(amount: amount)
        case .withdraw:
            result = store.withdrawToCash(amount: amount)
        case .buckYourself:
            result = store.buckYourself(amount: amount)
        case .spend:
            result = store.spend(amount: amount, note: note)
        }

        if let result {
            errorMessage = result
        } else {
            dismiss()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(BuckMeStore())
}
