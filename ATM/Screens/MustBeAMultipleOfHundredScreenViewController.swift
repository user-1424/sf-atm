//
//  MustBeAMultipleOfHundredScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol MustBeAMultipleOfHundredScreenViewControllerDelegate: AnyObject {
    func mustBeAMultipleOfHundredScreenViewControllerDidTapOkay()
}

class MustBeAMultipleOfHundredScreenViewController: ScreenViewController {

    weak var delegate: MustBeAMultipleOfHundredScreenViewControllerDelegate?
    
    @IBAction func okay() {
        delegate?.mustBeAMultipleOfHundredScreenViewControllerDidTapOkay()
    }

}
