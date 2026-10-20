import Foundation
import SwiftUI


@MainActor
final class NewTransactionViewModel: ObservableObject {

    @Published var id: String? = nil
    @Published var date: Date? = nil
    @Published var sum: Int = 0
    @Published var subCategory = ""
    @Published var category: CategoryEnum? = nil
    @Published var type: ExpensesType = .expense
    @Published var currency: Currency = .rub

    //CALCULATOR
    @Published var memo: Int = 0
    @Published var prevKey: String = "="
    @Published var needToErase = false

    init(transaction: Transaction? = nil) {
        if let transaction {
            self.id = transaction.id
            self.date = transaction.date
            self.sum = abs(transaction.sum)
            self.subCategory = transaction.subcategory
            self.category = transaction.category
            self.type = transaction.type
            self.currency = transaction.currency
        }
        
        print("\(Date()): INIT NewTransactionViewModel")
    }
    deinit {print("\(Date()): DEINIT NewTransactionViewModel")}

    func onPressHotkey(category: CategoryEnum, subcategory: String) -> Void {
        self.category = category
        self.subCategory = subcategory
        self.type = category.type
    }

    func validate() throws {
        guard self.sum != 0 && self.category != nil && !self.subCategory.isEmpty else {
            throw AppError.epmtyFields
        }
    }
    
    func makeTransaction() -> Transaction? {
        guard let category else { return nil }
        let trans = Transaction(
            id: self.id ?? UUID().uuidString,
            category: category,
            subcategory: self.subCategory,
            date: self.date ?? Date(),
            sum: self.type == .income ? self.sum : -self.sum,
            currency: self.currency,
            type: self.type
        )
        
        return trans
    }
}

//Calculator buttons
extension NewTransactionViewModel {
    func onPressDigit(number: String) -> Void {
        self.needToErase ? self.sum = 0 : nil
        let prevNumber = self.sum
        let newNumber = String(prevNumber) + number
        self.sum = Int(newNumber) ?? prevNumber
        self.needToErase = false
    }
    
    func onPressClear(btn: String) -> Void {
        self.sum = 0
        self.memo = 0
        self.prevKey = ""
    }
    
    func onPressBackspace(btn: String) -> Void {
        let str = String(sum)
        self.sum = str.count > 1 ? Int(str.dropLast())! : 0
    }
    
    func calcualte(key: String) -> Void {
        
        var calculated = 0
        switch prevKey {
        case "+":
            calculated = memo + sum
            self.memo = calculated
            self.sum = calculated
        case "-":
            calculated = memo - sum
            self.memo = calculated
            self.sum = calculated
        case "/":
            if self.sum != 0 {
                calculated = memo / sum
                self.memo = calculated
                self.sum = calculated
            }
        case "*":
            calculated = memo * sum
            self.memo = calculated
            self.sum = calculated
        default:
            self.memo = sum
        }
        self.prevKey = key // set last action as current for calculations
        self.needToErase = true //clear input for a new number after pushing OperationButton
    }
}
