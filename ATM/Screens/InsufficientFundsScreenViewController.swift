//
//  InsufficientFundsScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol InsufficientFundsScreenViewControllerDelegate: AnyObject {
    func insufficientFundsScreenViewControllerDidTapOkay()
}

class InsufficientFundsScreenViewController: ScreenViewController {

    weak var delegate: InsufficientFundsScreenViewControllerDelegate?
    
    @IBOutlet weak var balanceLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        balanceLabel.text = "Недостаточно средств на счёте\n\nВаш баланс: \(model.client.balance) ₽"
    }
        
    @IBAction func okay() {
        delegate?.insufficientFundsScreenViewControllerDidTapOkay()
    }
    
}
