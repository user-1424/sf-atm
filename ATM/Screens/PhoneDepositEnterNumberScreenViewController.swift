//
//  PhoneDepositEnterNumberScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol PhoneDepositEnterNumberScreenViewControllerDelegate: AnyObject {
    func phoneDepositEnterNumberScreenViewControllerDidTapBack()
    func unwindToMainScreen()
}

class PhoneDepositEnterNumberScreenViewController: ScreenViewController, PhoneDepositEnterAmountScreenViewControllerDelegate {

    weak var delegate: PhoneDepositEnterNumberScreenViewControllerDelegate?
    
    @IBOutlet weak var numberLabel: UILabel!
    
    @IBOutlet var digitButtons: [UIButton]!
    
    @IBOutlet weak var deleteButton: UIButton!
    
    @IBOutlet weak var nextButton: UIButton!
    
    private var _number = ""
    var number: String {
        get { _number }
        set {
            _number = newValue
            numberLabel.text = switch _number.count {
            case 0: "+7"
            case 1...3: "+7 \(_number)"
            case 4...6: "+7 \(_number.prefix(3)) \(_number.dropFirst(3).prefix(3))"
            case 7...8: "+7 \(_number.prefix(3)) \(_number.dropFirst(3).prefix(3))-\(_number.dropFirst(6).prefix(2))"
            case 9...: "+7 \(_number.prefix(3)) \(_number.dropFirst(3).prefix(3))-\(_number.dropFirst(6).prefix(2))-\(_number.dropFirst(8).prefix(2))"
            default: fatalError()
            }
            digitButtons.forEach { $0.isEnabled = (_number.count < 10) }
            deleteButton.isEnabled = (_number != "")
            nextButton.isEnabled = (_number.count == 10)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        number = ""
    }
    
    @IBAction func enterDigit(_ sender: UIButton) {
        number += sender.titleLabel!.text!
    }
    
    @IBAction func deleteDigit() {
        if number != "" { number = String(number.dropLast(1)) }
    }

    @IBAction func back() {
        delegate?.phoneDepositEnterNumberScreenViewControllerDidTapBack()
    }
    
    @IBAction func next() {
        let phoneDepositEnterAmountScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "PhoneDepositEnterAmountScreenViewController") as! PhoneDepositEnterAmountScreenViewController
        phoneDepositEnterAmountScreenViewController.number = numberLabel.text!
        phoneDepositEnterAmountScreenViewController.delegate = self
        screenNavigationController?.presentViewController(phoneDepositEnterAmountScreenViewController, animated: true)
    }
    
    func phoneDepositEnterAmountScreenViewControllerDidTapBack() {
        screenNavigationController?.dismissViewController(animated: true)
    }
    
    func unwindToMainScreen() {
        screenNavigationController?.dismissViewController()
        delegate?.unwindToMainScreen()
    }

}
