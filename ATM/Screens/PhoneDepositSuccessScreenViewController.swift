//
//  PhoneDepositSuccessScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol PhoneDepositSuccessScreenViewControllerDelegate: AnyObject {
    func phoneDepositSuccessScreenViewControllerDidTapOkay()
}

class PhoneDepositSuccessScreenViewController: ScreenViewController {

    var number = ""
    
    var amount = 0
    
    weak var delegate: PhoneDepositSuccessScreenViewControllerDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        model.client.balance -= Int64(amount)
        
        let transaction = Transaction(context: model.context)
        transaction.time = Date()
        transaction.amount = Int64(-amount)
        transaction.comment = "Пополнение баланса телефонного номера \(number)"
        model.client.addToTransactions(transaction)
        
        try! model.context.save()
    }
    
    @IBAction func okay() {
        delegate?.phoneDepositSuccessScreenViewControllerDidTapOkay()
    }
    
}
