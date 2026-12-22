//
//  PhoneUPIHistoryView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 22/12/26.
//

import SwiftUI

// MARK: - Models
enum TransactionType: String, CaseIterable, Identifiable {
    case all = "All"
    case paid = "Paid"
    case received = "Received"
    case transfer = "Self Transfer"
    
    var id: String { rawValue }
}

enum TransactionBank: Equatable {
    case icici
    case boi
    case sbi
}

struct HistoryTransaction: Identifiable, Equatable {
    let id = UUID()
    let label: String
    let title: String
    let dateText: String
    let amountText: String
    let isCredit: Bool
    let type: TransactionType
    let bankActionText: String
    let bank: TransactionBank
    let utrNumber: String
    let useBrandIconOnLeft: Bool
}

// MARK: - Main Single-Page View
struct PhoneUPIHistoryView: View {
    // Interactive State
    @State private var selectedTab: BottomTab = .history
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var selectedFilter: TransactionType = .all
    @State private var showFilterSheet: Bool = false
    @State private var showStatementsSheet: Bool = false
    @State private var selectedTransaction: HistoryTransaction? = nil
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    enum BottomTab: String, CaseIterable {
        case home = "Home"
        case search = "Search"
        case alerts = "Alerts"
        case history = "History"
    }
    
    // Transaction Data (Matched verbatim to IMG_0416.PNG)
    private let transactions: [HistoryTransaction] = [
        HistoryTransaction(
            label: "Paid to",
            title: "MR TANDOOR",
            dateText: "Yesterday",
            amountText: "₹10",
            isCredit: false,
            type: .paid,
            bankActionText: "Debited from",
            bank: .icici,
            utrNumber: "435619283741",
            useBrandIconOnLeft: false
        ),
        HistoryTransaction(
            label: "Received from",
            title: "KAMLESH PANDEY",
            dateText: "20 December",
            amountText: "+ ₹177",
            isCredit: true,
            type: .received,
            bankActionText: "Credited to",
            bank: .boi,
            utrNumber: "435512908312",
            useBrandIconOnLeft: false
        ),
        HistoryTransaction(
            label: "Transfer to",
            title: "********XX66",
            dateText: "20 December",
            amountText: "₹2,177",
            isCredit: false,
            type: .transfer,
            bankActionText: "Debited from",
            bank: .sbi,
            utrNumber: "435509118274",
            useBrandIconOnLeft: true
        ),
        HistoryTransaction(
            label: "Paid to",
            title: "Lisu Bettel Shop",
            dateText: "16 December",
            amountText: "₹5",
            isCredit: false,
            type: .paid,
            bankActionText: "Debited from",
            bank: .icici,
            utrNumber: "435188420911",
            useBrandIconOnLeft: false
        ),
        HistoryTransaction(
            label: "Paid to",
            title: "SANDEEP TEA STALL",
            dateText: "13 December",
            amountText: "₹5",
            isCredit: false,
            type: .paid,
            bankActionText: "Debited from",
            bank: .icici,
            utrNumber: "434872310455",
            useBrandIconOnLeft: false
        )
    ]
    
    private var filteredTransactions: [HistoryTransaction] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return transactions.filter { item in
            let matchesType = (selectedFilter == .all) || (item.type == selectedFilter)
            let matchesQuery = query.isEmpty
            || item.title.localizedCaseInsensitiveContains(query)
            || item.label.localizedCaseInsensitiveContains(query)
            || item.amountText.localizedCaseInsensitiveContains(query)
            || item.dateText.localizedCaseInsensitiveContains(query)
            return matchesType && matchesQuery
        }
    }
    
    // Design System Colors (Matched strictly to IMG_0416.PNG)
    private let phonePePurpleBright = Color(red: 0.44, green: 0.10, blue: 0.78)
    private let searchFieldBg = Color(red: 0.96, green: 0.95, blue: 0.99)
    private let iconCircleBg = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let textSecondary = Color(red: 0.46, green: 0.47, blue: 0.50)
    private let creditGreen = Color(red: 0.06, green: 0.58, blue: 0.24)
    private let iciciOrange = Color(red: 0.95, green: 0.43, blue: 0.13)
    private let iciciMaroon = Color(red: 0.68, green: 0.14, blue: 0.14)
    private let sbiBlue = Color(red: 0.04, green: 0.44, blue: 0.88)
    private let boiBlue = Color(red: 0.06, green: 0.48, blue: 0.86)
    private let dividerGray = Color.gray.opacity(0.18)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Right Help Icon
                HStack {
                    Spacer()
                    Button {
                        triggerAlert(
                            title: "History Help",
                            message: "Search past payments, filter by type, or download your monthly statements."
                        )
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(textPrimary)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
                
                // 2. Scrollable History Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Title + "My Statements" Pill Button
                        HStack(alignment: .center) {
                            Text("History")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            Spacer()
                            
                            Button {
                                showStatementsSheet = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "arrow.down.circle")
                                        .font(.system(size: 16, weight: .medium))
                                    Text("My Statements")
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(textPrimary)
                                .padding(.horizontal, 16)
                                .frame(height: 40)
                                .background(Color.white)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(Color.gray.opacity(0.24), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 6)
                        
                        // Soft Lavender Search Pill with Filter Icon
                        searchTransactionsBar
                            .padding(.horizontal, 16)
                            .padding(.top, 18)
                        
                        // Month Summary Header ("DEC 2026" | "₹467 >")
                        Button {
                            triggerAlert(
                                title: "December 2026 Summary",
                                message: "Net spend shown for DEC 2026 is ₹467 across your recent UPI transactions."
                            )
                        } label: {
                            HStack {
                                Text("DEC 2026")
                                    .font(.system(size: 13.5, weight: .medium))
                                    .foregroundColor(textPrimary.opacity(0.82))
                                    .tracking(1.6)
                                
                                Spacer()
                                
                                HStack(spacing: 6) {
                                    Text("₹467")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(textPrimary.opacity(0.82))
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(textSecondary)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 26)
                            .padding(.bottom, 16)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        
                        // Transaction Rows List
                        if filteredTransactions.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.system(size: 34, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No transactions found")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(filteredTransactions) { item in
                                    transactionRow(item)
                                    
                                    Divider()
                                        .padding(.leading, 78)
                                        .background(dividerGray)
                                }
                            }
                        }
                        
                        Spacer(minLength: 110)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onTapGesture {
                    isSearchFocused = false
                }
            }
            
            // 3. Sticky Bottom Navigation Bar (History tab active)
            bottomNavigationBar
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showFilterSheet) {
            filterSheet
                .presentationDetents([.height(290)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showStatementsSheet) {
            statementsSheet
                .presentationDetents([.height(260)])
                .presentationCornerRadius(24)
        }
        .sheet(item: $selectedTransaction) { txn in
            transactionDetailSheet(txn)
                .presentationDetents([.height(310)])
                .presentationCornerRadius(24)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Search Transactions Pill Bar
    private var searchTransactionsBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(textPrimary)
            
            TextField("Search transactions", text: $searchText)
                .font(.system(size: 16.5))
                .foregroundColor(textPrimary)
                .focused($isSearchFocused)
                .autocorrectionDisabled(true)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.gray.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            
            Rectangle()
                .fill(Color.gray.opacity(0.28))
                .frame(width: 1, height: 24)
            
            Button {
                isSearchFocused = false
                showFilterSheet = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(selectedFilter == .all ? textPrimary : phonePePurpleBright)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .frame(height: 54)
        .background(searchFieldBg)
        .clipShape(Capsule())
    }
    
    // MARK: - Transaction Row
    private func transactionRow(_ item: HistoryTransaction) -> some View {
        Button {
            selectedTransaction = item
        } label: {
            HStack(alignment: .top, spacing: 14) {
                // Left Circular Icon / ICICI Brand Mark
                if item.useBrandIconOnLeft {
                    iciciLogoBadge(size: 36)
                        .frame(width: 44, height: 44)
                } else {
                    ZStack {
                        Circle()
                            .fill(iconCircleBg)
                            .frame(width: 44, height: 44)
                        Image(systemName: item.isCredit ? "arrow.down.left" : "arrow.up.right")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textPrimary)
                    }
                }
                
                // Right Content Column
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.label)
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                    
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title)
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(textPrimary)
                        
                        Spacer()
                        
                        Text(item.amountText)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(item.isCredit ? creditGreen : textPrimary)
                    }
                    
                    HStack {
                        Text(item.dateText)
                            .font(.system(size: 14))
                            .foregroundColor(textSecondary)
                        
                        Spacer()
                        
                        HStack(spacing: 6) {
                            Text(item.bankActionText)
                                .font(.system(size: 14))
                                .foregroundColor(textSecondary)
                            
                            smallBankBadge(for: item.bank)
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Bank Badges
    @ViewBuilder
    private func smallBankBadge(for bank: TransactionBank) -> some View {
        switch bank {
        case .icici:
            iciciLogoBadge(size: 16)
        case .boi:
            ZStack {
                Circle()
                    .fill(boiBlue)
                    .frame(width: 18, height: 18)
                Image(systemName: "star.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.orange)
            }
        case .sbi:
            ZStack {
                Circle()
                    .fill(sbiBlue)
                    .frame(width: 18, height: 18)
                VStack(spacing: 0) {
                    Circle().fill(Color.white).frame(width: 4, height: 4)
                    Rectangle().fill(Color.white).frame(width: 1.5, height: 5)
                }
                .offset(y: 1.5)
            }
        }
    }
    
    private func iciciLogoBadge(size: CGFloat) -> some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [iciciOrange, iciciMaroon],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size, height: size)
            .overlay(
                Text("i")
                    .font(.system(size: size * 0.56, weight: .heavy, design: .serif))
                    .italic()
                    .foregroundColor(.white)
            )
    }
    
    // MARK: - Interactive Sheets
    private var filterSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Filter Transactions")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            ForEach(TransactionType.allCases) { type in
                Button {
                    selectedFilter = type
                    showFilterSheet = false
                } label: {
                    HStack {
                        Text(type.rawValue)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textPrimary)
                        Spacer()
                        if selectedFilter == type {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(phonePePurpleBright)
                        }
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 46)
                    .background(selectedFilter == type ? searchFieldBg : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .padding(.horizontal, 22)
    }
    
    private var statementsSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("My Statements")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            Text("Download a PDF summary of your December 2026 transactions.")
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
            
            Spacer()
            
            Button {
                showStatementsSheet = false
                triggerAlert(
                    title: "Statement Ready",
                    message: "Your DEC 2026 PhonePe statement PDF has been prepared."
                )
            } label: {
                Text("Download DEC 2026 Statement")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(phonePePurpleBright)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    private func transactionDetailSheet(_ txn: HistoryTransaction) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(txn.label)
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                    Text(txn.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textPrimary)
                }
                Spacer()
                Text(txn.amountText)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(txn.isCredit ? creditGreen : textPrimary)
            }
            .padding(.top, 24)
            
            Divider()
            
            HStack {
                Text("Date")
                    .foregroundColor(textSecondary)
                Spacer()
                Text(txn.dateText)
                    .foregroundColor(textPrimary)
            }
            .font(.system(size: 14.5))
            
            HStack {
                Text("UTR / Reference")
                    .foregroundColor(textSecondary)
                Spacer()
                Text(txn.utrNumber)
                    .foregroundColor(textPrimary)
            }
            .font(.system(size: 14.5))
            
            Spacer()
            
            Button {
                UIPasteboard.general.string = txn.utrNumber
                selectedTransaction = nil
                triggerAlert(title: "UTR Copied", message: "Reference \(txn.utrNumber) copied to clipboard.")
            } label: {
                Text("Copy UTR Reference")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(phonePePurpleBright)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    // MARK: - Sticky Bottom Navigation Bar
    private var bottomNavigationBar: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                tabButton(.home, icon: "house")
                tabButton(.search, icon: "magnifyingglass")
                
                // Center Spacer for Floating QR Button
                Spacer().frame(width: 72)
                
                tabButton(.alerts, icon: "bell")
                tabButton(.history, icon: "clock.fill")
            }
            .padding(.top, 10)
            .padding(.bottom, 22)
            .background(
                Color.white
                    .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: -3)
                    .ignoresSafeArea(edges: .bottom)
            )
            
            // Center Floating Purple QR Button
            Button {
                triggerAlert(title: "Scan & Pay", message: "Opening QR code camera scanner.")
            } label: {
                ZStack {
                    Circle()
                        .fill(phonePePurpleBright)
                        .frame(width: 58, height: 58)
                        .shadow(color: phonePePurpleBright.opacity(0.35), radius: 8, x: 0, y: 4)
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .offset(y: -20)
        }
    }
    
    private func tabButton(_ tab: BottomTab, icon: String) -> some View {
        let isSelected = (selectedTab == tab)
        return Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                Text(tab.rawValue)
                    .font(.system(size: 11.5, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? textPrimary : textSecondary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PhoneUPIHistoryView()
}
