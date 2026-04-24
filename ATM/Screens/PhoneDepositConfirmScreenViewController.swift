//
//  PhoneDepositConfirmScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol PhoneDepositConfirmScreenViewControllerDelegate: AnyObject {
    func phoneDepositConfirmScreenViewControllerDidTapBack()
    func unwindToMainScreen()
}

class PhoneDepositConfirmScreenViewController: ScreenViewController, PhoneDepositSuccessScreenViewControllerDelegate {

    var number = ""
    
    var amount = 0
    
    weak var delegate: PhoneDepositConfirmScreenViewControllerDelegate?
    
    @IBOutlet weak var confirmationLabel: UILabel!
    
    @IBOutlet weak var confirmButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        confirmationLabel.text = "Вы хотите пополнить баланс телефонного номера \(number) на \(amount) ₽?"
        var configuration = confirmButton.configuration!
        configuration.title = "Пополнить на \(amount) ₽"
        confirmButton.configuration = configuration
    }
    
    @IBAction func back() {
        delegate?.phoneDepositConfirmScreenViewControllerDidTapBack()
    }
    
    @IBAction func okay() {
        let phoneDepositSuccessScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "PhoneDepositSuccessScreenViewController") as! PhoneDepositSuccessScreenViewController
        phoneDepositSuccessScreenViewController.number = number
        phoneDepositSuccessScreenViewController.amount = amount
        phoneDepositSuccessScreenViewController.delegate = self
        screenNavigationController?.presentViewController(phoneDepositSuccessScreenViewController)
    }
    
    func phoneDepositSuccessScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController()
        delegate?.unwindToMainScreen()
    }

}
