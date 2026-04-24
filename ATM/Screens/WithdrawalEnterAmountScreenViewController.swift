//
//  WithdrawalEnterAmountScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol WithdrawalEnterAmountScreenViewControllerDelegate: AnyObject {
    func withdrawalEnterAmountScreenViewControllerDidTapBack()
    func unwindToMainScreen()
}

class WithdrawalEnterAmountScreenViewController: ScreenViewController, MustBeAMultipleOfHundredScreenViewControllerDelegate, InsufficientFundsScreenViewControllerDelegate, OutOfCashScreenViewControllerDelegate, WithdrawalConfirmScreenViewControllerDelegate {

    weak var delegate: WithdrawalEnterAmountScreenViewControllerDelegate?
    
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
        delegate?.withdrawalEnterAmountScreenViewControllerDidTapBack()
    }
    
    @IBAction func next() {
        let amount = Int(amount)!
        if amount % 100 != 0 {
            let mustBeAMultipleOfHundredScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "MustBeAMultipleOfHundredScreenViewController") as! MustBeAMultipleOfHundredScreenViewController
            mustBeAMultipleOfHundredScreenViewController.delegate = self
            screenNavigationController?.presentViewControllerModally(mustBeAMultipleOfHundredScreenViewController, animated: true)
            return
        }
        if amount > model.client.balance {
            let insufficientFundsScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "InsufficientFundsScreenViewController") as! InsufficientFundsScreenViewController
            insufficientFundsScreenViewController.delegate = self
            screenNavigationController?.presentViewControllerModally(insufficientFundsScreenViewController, animated: true)
            return
        }
        let (collectedBanknotes, _) = Banknote.collect(amount, in: model.atm.banknotes)
        if collectedBanknotes == [] {
            let outOfCashScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "OutOfCashScreenViewController") as! OutOfCashScreenViewController
            outOfCashScreenViewController.delegate = self
            screenNavigationController?.presentViewControllerModally(outOfCashScreenViewController, animated: true)
            return
        }
        let withdrawalConfirmScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "WithdrawalConfirmScreenViewController") as! WithdrawalConfirmScreenViewController
        withdrawalConfirmScreenViewController.amount = amount
        withdrawalConfirmScreenViewController.delegate = self
        screenNavigationController?.presentViewController(withdrawalConfirmScreenViewController, animated: true)
    }
    
    func mustBeAMultipleOfHundredScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func insufficientFundsScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func outOfCashScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func withdrawalConfirmScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func unwindToMainScreen() {
        screenNavigationController?.dismissViewController()
        delegate?.unwindToMainScreen()
    }

}
