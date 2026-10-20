import SwiftUI

enum NumberPadType {
    case exchange, original
}

@MainActor
protocol TransactionSendable {
    var hotkeys: [Hotkey] { get }

    func sendNewTransaction(transaction: Transaction) async throws -> Void
}

struct NewTransactionForm: View, ToastPresentable {

    @State private var toast: ToastType?
    @State private var isExchange: Bool = false // The state for keyboards and number bars
    @State private var selectedNumberPad: NumberPadType = .original

    @StateObject var viewModel: NewTransactionViewModel
    @StateObject var viewModelExchange: NewTransactionViewModel
    var homeVM: any TransactionSendable
    var onSubmit: (Transaction) async throws -> Void
    @EnvironmentObject var rootViewModel: RootTabViewModel
    @AppStorage("newTransCurrency") private var newTransCurrency: Currency = .usd

    @Environment(\.presentationMode) var presentationMode
    
    init(
        viewModel: @autoclosure @escaping () -> NewTransactionViewModel,
        viewModelExchange: @autoclosure @escaping () -> NewTransactionViewModel,
        homeVM: any TransactionSendable,
        onSubmit: @escaping (Transaction) async throws -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        _viewModelExchange = StateObject(wrappedValue: viewModelExchange())
        self.homeVM = homeVM
        self.onSubmit = onSubmit
    }

    var body: some View {
        ZStack(alignment: .top) {

            VStack {
                Type_CategoryView(
                    selection: $viewModel.category,
                    type: $viewModel.type
                )
                VStack {
                    Spacer(minLength: 0)
                    //  Sum & Desciption
                    NumberPad(
                        sum: viewModel.sum,
                        type: viewModel.type,
                        currency: viewModel.currency,
                        switchCurrency: {
                            newTransCurrency = viewModel.currency.next
                            viewModel.currency = viewModel.currency.next
                        },
                        onSwipeRight: { viewModel.onPressBackspace(btn: "") },
                        isExchange: false
                    )
                    .foregroundColor( selectedNumberPad == .original && isExchange ? Color.accentColor : nil )
                    .onTapGesture { selectedNumberPad = .original }

                    if isExchange {
                        NumberPad(
                            sum: viewModelExchange.sum,
                            type: viewModelExchange.type,
                            currency: viewModelExchange.currency,
                            switchCurrency: { viewModelExchange.currency = viewModelExchange.currency.next },
                            onSwipeRight: { viewModelExchange.onPressBackspace(btn: "") },
                            isExchange: true
                        )
                        .foregroundColor( selectedNumberPad == .exchange ? Color.accentColor : nil )
                        .onTapGesture { selectedNumberPad = .exchange }
                    } else {
                        SubcategoryInput(subcategory: $viewModel.subCategory)
                            .frame(height: 30)
                        SliderPad(
                            onPressOperationButton: viewModel.calcualte,
                            onPressHotkey: viewModel.onPressHotkey,
                            homeVM: homeVM
                        )
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal)

                switch selectedNumberPad {
                case .exchange:
                    Keyboard(
                        viewModel: viewModelExchange,
                        onSwipeUp: {
                            do {
                                try viewModel.validate()
                                presentationMode.wrappedValue.dismiss()
                                try await sendTransaction()
                            } catch let error as AppError {
                                showToast(.error(error.description), binding: $toast)
                            }
                        }
                    )
                case .original:
                    Keyboard(
                        viewModel: viewModel,
                        onSwipeUp: {
                            do {
                                try viewModel.validate()
                                presentationMode.wrappedValue.dismiss()
                                try await sendTransaction()
                            } catch let error as AppError {
                                showToast(.error(error.description), binding: $toast)
                            }
                        }
                    )
                }
            }

            if let toast = toast {
                ToastBanner(type: toast)
                    .zIndex(1)
            }
        }
        .animation(.easeInOut, value: toast)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    onPressExchange()
                } label: {
                    Label("Exchange", systemImage: "arrow.trianglehead.2.clockwise")
                        .labelStyle(.titleAndIcon)
                        .font(.custom("DMSans-Regular", size: 12))
                        .padding([.horizontal], 10)
                }
                .buttonStyle(.plain)
                
            }
        }
        .foregroundColor(.white)
        .background(BackgroundCloud(height: 1500).offset(y:700))
        .background(BackgroundCloud(posX: -30, posY: -140, width: 700, height: 450))
        .background(Color.bg_main.ignoresSafeArea())
        .onAppear {
            viewModel.currency = newTransCurrency
            viewModelExchange.currency = newTransCurrency
        }

    }

    // MARK: - Methods
    private func sendTransaction() async throws -> Void {
        guard let transaction = viewModel.makeTransaction() else { throw AppError.epmtyFields }
        try await onSubmit(transaction)
        // Send the second transaction only if the exchange mode is ON
        if isExchange {
            if let category = viewModelExchange.category {
                let transaction = Transaction(
                    id: UUID().uuidString,
                    category: category,
                    subcategory: viewModelExchange.subCategory,
                    date: Date(),
                    sum: viewModelExchange.sum,
                    currency: viewModelExchange.currency,
                    type: viewModelExchange.type
                )
                try await onSubmit(transaction)
            }
        }
    }
    
    private func onPressExchange() {
        isExchange.toggle()
        if viewModel.type == .exchange {
            viewModel.type = .expense
            viewModel.category = nil
            viewModel.subCategory = ""
        } else {
            viewModel.type = .exchange
            viewModel.category = .cat14
            viewModel.subCategory = "обмен"
        }
        viewModelExchange.currency = viewModel.currency
        viewModelExchange.type = .exchange
        viewModelExchange.category = .cat14
        viewModelExchange.subCategory = "обмен"
        
        if selectedNumberPad == .exchange {selectedNumberPad = .original}
    }
}

struct NewTransactionForm_Previews: PreviewProvider {
    static var previews: some View {
        let mockHomeVM = MockHomeViewModel()
        let vm = NewTransactionViewModel()
        let vmEx = NewTransactionViewModel()
        NewTransactionForm(viewModel: vm, viewModelExchange: vmEx, homeVM: mockHomeVM) { trans in
            
        }
    }
}
