//
//  DepositSuccessScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol DepositSuccessScreenViewControllerDelegate: AnyObject {
    func depositSuccessScreenViewControllerDidTapOkay()
}

class DepositSuccessScreenViewController: ScreenViewController {

    weak var delegate: DepositSuccessScreenViewControllerDelegate?
    
    @IBOutlet weak var successLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let depositedBanknotes = (atmAndWalletViewController?.mechanismBanknotes)!
        let amount = depositedBanknotes.reduce(0) { $0 + $1.rawValue }
        
        model.client.balance += Int64(amount)
        model.atm.banknotes += depositedBanknotes
        model.wallet.banknotes = (atmAndWalletViewController?.walletBanknotes)!
        
        let transaction = Transaction(context: model.context)
        transaction.time = Date()
        transaction.amount = Int64(amount)
        transaction.comment = "Пополнение счёта наличными"
        model.client.addToTransactions(transaction)
        
        try! model.context.save()
        
        atmAndWalletViewController?.setMechanismBanknotes([])
        
        successLabel.text = "На Ваш счёт зачислено \(amount) ₽"
    }
    
    @IBAction func okay() {
        delegate?.depositSuccessScreenViewControllerDidTapOkay()
    }

}
