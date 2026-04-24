//
//  WithdrawalConfirmScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol WithdrawalConfirmScreenViewControllerDelegate: AnyObject {
    func withdrawalConfirmScreenViewControllerDidTapBack()
    func unwindToMainScreen()
}

class WithdrawalConfirmScreenViewController: ScreenViewController, WithdrawalTakeCashScreenViewControllerDelegate {
    
    var amount = 0
    
    weak var delegate: WithdrawalConfirmScreenViewControllerDelegate?

    @IBOutlet weak var confirmationLabel: UILabel!
    
    @IBOutlet weak var confirmButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        confirmationLabel.text = "Вы хотите снять со счёта \(amount) ₽?"
        var configuration = confirmButton.configuration!
        configuration.title = "Cнять \(amount) ₽"
        confirmButton.configuration = configuration
    }
    
    @IBAction func back() {
        delegate?.withdrawalConfirmScreenViewControllerDidTapBack()
    }
    
    @IBAction func okay() {
        let withdrawalTakeCashScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "WithdrawalTakeCashScreenViewController") as! WithdrawalTakeCashScreenViewController
        withdrawalTakeCashScreenViewController.amount = amount
        withdrawalTakeCashScreenViewController.delegate = self
        screenNavigationController?.presentViewController(withdrawalTakeCashScreenViewController)
    }
    
    func withdrawalTakeCashScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController()
        delegate?.unwindToMainScreen()
    }

}
