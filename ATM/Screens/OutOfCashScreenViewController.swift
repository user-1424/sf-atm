//
//  OutOfCashScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol OutOfCashScreenViewControllerDelegate: AnyObject {
    func outOfCashScreenViewControllerDidTapOkay()
}

class OutOfCashScreenViewController: ScreenViewController {

    weak var delegate: OutOfCashScreenViewControllerDelegate?
    
    @IBAction func okay() {
        delegate?.outOfCashScreenViewControllerDidTapOkay()
    }

}
