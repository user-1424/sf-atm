//
//  PhoneDepositEnterAmountScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol PhoneDepositEnterAmountScreenViewControllerDelegate: AnyObject {
    func phoneDepositEnterAmountScreenViewControllerDidTapBack()
    func unwindToMainScreen()
}

class PhoneDepositEnterAmountScreenViewController: ScreenViewController, InsufficientFundsScreenViewControllerDelegate, PhoneDepositConfirmScreenViewControllerDelegate {

    var number = ""
    
    weak var delegate: PhoneDepositEnterAmountScreenViewControllerDelegate?
    
    @IBOutlet weak var amountLabel: UILabel!
    
    @IBOutlet weak var zeroButton: UIButton!
    
    @IBOutlet weak var deleteButton: UIButton!
    
    @IBOutlet weak var nextButton: UIButton!
    
    private var _amount = ""
    var amount: String {
        get { _amount }
        set {
            _amount = newValue
            amountLabel.text = (_amount == "") ? "₽" : "\(_amount) ₽"
            zeroButton.isEnabled = (_amount != "")
            deleteButton.isEnabled = (_amount != "")
            nextButton.isEnabled = (_amount != "")
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        amount = ""
    }
    
    @IBAction func enterDigit(_ sender: UIButton) {
        amount += sender.titleLabel!.text!
    }
    
    @IBAction func deleteDigit() {
        if amount != "" { amount = String(amount.dropLast(1)) }
    }
    
    @IBAction func back() {
        delegate?.phoneDepositEnterAmountScreenViewControllerDidTapBack()
    }
    
    @IBAction func next() {
        let amount = Int(amount)!
        if amount > model.client.balance {
            let insufficientFundsScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "InsufficientFundsScreenViewController") as! InsufficientFundsScreenViewController
            insufficientFundsScreenViewController.delegate = self
            screenNavigationController?.presentViewControllerModally(insufficientFundsScreenViewController, animated: true)
            return
        }
        let phoneDepositConfirmScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "PhoneDepositConfirmScreenViewController") as! PhoneDepositConfirmScreenViewController
        phoneDepositConfirmScreenViewController.number = number
        phoneDepositConfirmScreenViewController.amount = amount
        phoneDepositConfirmScreenViewController.delegate = self
        screenNavigationController?.presentViewController(phoneDepositConfirmScreenViewController, animated: true)
    }
    
    func insufficientFundsScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController(animated: true)
    }

    func phoneDepositConfirmScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func unwindToMainScreen() {
        screenNavigationController?.dismissViewController()
        delegate?.unwindToMainScreen()
    }

}
