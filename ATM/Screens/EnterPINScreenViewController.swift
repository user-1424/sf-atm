//
//  EnterPINScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol EnterPINScreenViewControllerDelegate: AnyObject {
    func enterPINScreenViewControllerDidTapExit()
}

class EnterPINScreenViewController: ScreenViewController, WrongPINScreenViewControllerDelegate, MainScreenViewControllerDelegate {
    
    weak var delegate: EnterPINScreenViewControllerDelegate!

    @IBOutlet weak var pinLabel: UILabel!
    
    @IBOutlet weak var deleteButton: UIButton!

    private var _pin = ""
    var pin: String {
        get { _pin }
        set {
            _pin = newValue
            pinLabel.text = (_pin == "") ? " " : _pin.split(separator: "").map { _ in "•" }.joined(separator: "  ")
            deleteButton.isEnabled = (_pin != "")
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        pin = ""
    }
    
    @IBAction func enterDigit(_ sender: UIButton) {
        pin += sender.titleLabel!.text!
        if pin.count == 4 {
            if pin == model.client.pinCode {
                let mainScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "MainScreenViewController") as! MainScreenViewController
                mainScreenViewController.delegate = self
                screenNavigationController?.presentViewController(mainScreenViewController)
            } else {
                let wrongPINScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "WrongPINScreenViewController") as! WrongPINScreenViewController
                wrongPINScreenViewController.delegate = self
                screenNavigationController?.presentViewControllerModally(wrongPINScreenViewController, animated: true)
            }
        }
    }
    
    func mainScreenViewControllerDidTapExit() {
        screenNavigationController?.dismissViewController()
        delegate.enterPINScreenViewControllerDidTapExit()
    }

    func wrongPINScreenViewControllerDidTapOkay() {
        pin = ""
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    @IBAction func deleteDigit() {
        if pin != "" { pin = String(pin.dropLast(1)) }
    }
    
    @IBAction func exit() {
        delegate.enterPINScreenViewControllerDidTapExit()
    }

}
