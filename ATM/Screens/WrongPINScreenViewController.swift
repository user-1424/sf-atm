//
//  WrongPINScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol WrongPINScreenViewControllerDelegate: AnyObject {
    func wrongPINScreenViewControllerDidTapOkay()
}

class WrongPINScreenViewController: ScreenViewController {

    weak var delegate: WrongPINScreenViewControllerDelegate!

    @IBAction func exit() {
        delegate.wrongPINScreenViewControllerDidTapOkay()
    }
    
}
