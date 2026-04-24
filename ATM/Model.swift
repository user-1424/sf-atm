//
//  Model.swift
//  ATM
//
//  Created by Сергей Яковлев on 30.10.2025.
//

import Foundation
import CoreData

public enum Banknote: Int, CaseIterable {
    case oneHundred = 100
    case twoHundred = 200
    case fiveHundred = 500
    case oneThousand = 1000
    case twoThousand = 2000
    case fiveThousand = 5000
}

// Partially written by Google Gemini
extension Array where Element: Equatable {
    
    mutating func removeNInstances(of elementToRemove: Element, count n: Int) -> [Element] {
        var result: [Element] = []
        var removedCount = 0
        removeAll { element in
            if element == elementToRemove && removedCount < n {
                result.append(element)
                removedCount += 1
                return true
            }
            return false
        }
        return result
    }
    
}

extension Banknote {
    
    static func collect(_ amount: Int, in banknotes: [Banknote]) -> ([Banknote], [Banknote]) {
        var amount = amount
        var collectedBanknotes: [Banknote]  = []
        var remainingBanknotes = banknotes
        for denomination in allCases.reversed() {
            let count = min(amount / denomination.rawValue, remainingBanknotes.count(where: { $0 == denomination }))
            amount -= count * denomination.rawValue
            collectedBanknotes += remainingBanknotes.removeNInstances(of: denomination, count: count)
        }
        return (amount > 0) ? ([], banknotes) : (collectedBanknotes, remainingBanknotes)
    }
    
}

extension ATM {
    
    public var banknotes: [Banknote] {
        get {
            return rawBanknotes!.split(separator: ",").map { Banknote(rawValue: Int($0)!)! }
        }
        set {
            rawBanknotes = newValue.map { String($0.rawValue) }.joined(separator: ",")
        }
    }
    
}

extension Wallet {

    public var banknotes: [Banknote] {
        get {
            return rawBanknotes!.split(separator: ",").map { Banknote(rawValue: Int($0)!)! }
        }
        set {
            rawBanknotes = newValue.map { String($0.rawValue) }.joined(separator: ",")
        }
    }

}

class Model {
    
    let persistentContainer: NSPersistentContainer
    
    let context: NSManagedObjectContext
    
    var atm: ATM!
    
    var wallet: Wallet!
    
    var client: Client!
    
    init() {
        persistentContainer = NSPersistentContainer(name: "Model")
        persistentContainer.loadPersistentStores { (storeDescription, error) in
        }
        
        context = persistentContainer.viewContext

        if try! context.count(for: ATM.fetchRequest()) == 0 {
            let atm = ATM(context: context)
            atm.banknotes =
                Array(repeating: .oneHundred, count: 5) +
                Array(repeating: .twoHundred, count: 3) +
                Array(repeating: .fiveHundred, count: 2) +
                Array(repeating: .oneThousand, count: 1) +
                Array(repeating: .twoThousand, count: 1) +
                Array(repeating: .fiveThousand, count: 1)
            try! context.save()
        }

        if try! context.count(for: Wallet.fetchRequest()) == 0 {
            let wallet = Wallet(context: context)
            wallet.banknotes = [.oneHundred, .oneHundred, .twoHundred, .fiveHundred]
            try! context.save()
        }
        
        if try! context.count(for: Client.fetchRequest()) == 0 {
            let client = Client(context: context)
            client.pinCode = "1234"
            client.balance = 10500
            
            let formatStyle = Date.ISO8601FormatStyle().dateTimeSeparator(.space)

            let transaction = Transaction(context: context)
            transaction.time = try! formatStyle.parse("2025-10-21 12:15:37+03:00")
            transaction.amount = 10500
            transaction.comment = "Пополнение счёта наличными"
            client.addToTransactions(transaction)
            try! context.save()
        }
        
        atm = try! context.fetch(ATM.fetchRequest()).first!

        wallet = try! context.fetch(Wallet.fetchRequest()).first!
        
        client = try! context.fetch(Client.fetchRequest()).first!
    }
    
}

var model = Model()
