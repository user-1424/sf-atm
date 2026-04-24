//
//  MainScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol MainScreenViewControllerDelegate: AnyObject {
    func mainScreenViewControllerDidTapExit()
}

class MainScreenViewController: ScreenViewController, BalanceAndHistoryScreenViewControllerDelegate, WithdrawalEnterAmountScreenViewControllerDelegate, DepositPutCashScreenViewControllerDelegate, PhoneDepositEnterNumberScreenViewControllerDelegate {

    weak var delegate: MainScreenViewControllerDelegate?
    
    @IBAction func balanceAndHistory() {
        let balanceAndHistoryScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(identifier: "BalanceAndHistoryScreenViewController") as! BalanceAndHistoryScreenViewController
        balanceAndHistoryScreenViewController.delegate = self
        screenNavigationController?.presentViewController(balanceAndHistoryScreenViewController, animated: true)
    }
    
    func balanceAndHistoryScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    @IBAction func withdrawal() {
        let withdrawalEnterAmountScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "WithdrawalEnterAmountScreenViewController") as! WithdrawalEnterAmountScreenViewController
        withdrawalEnterAmountScreenViewController.delegate = self
        screenNavigationController?.presentViewController(withdrawalEnterAmountScreenViewController, animated: true)
    }
    
    func withdrawalEnterAmountScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    @IBAction func deposit() {
        let depositPutCashScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "DepositPutCashScreenViewController") as! DepositPutCashScreenViewController
        depositPutCashScreenViewController.delegate = self
        screenNavigationController?.presentViewController(depositPutCashScreenViewController, animated: true)
    }
    
    func depositPutCashScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    @IBAction func phoneDeposit() {
        let phoneDepositEnterNumberScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "PhoneDepositEnterNumberScreenViewController") as! PhoneDepositEnterNumberScreenViewController
        phoneDepositEnterNumberScreenViewController.delegate = self
        screenNavigationController?.presentViewController(phoneDepositEnterNumberScreenViewController, animated: true)
    }
    
    func phoneDepositEnterNumberScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func unwindToMainScreen() {
        screenNavigationController?.dismissViewController()
    }
    
    @IBAction func exit() {
        delegate?.mainScreenViewControllerDidTapExit()
    }
        
}
