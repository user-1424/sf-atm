//
//  DepositPutCashScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit
import AVFoundation

protocol DepositPutCashScreenViewControllerDelegate: AnyObject {
    func depositPutCashScreenViewControllerDidTapBack()
    func unwindToMainScreen()
}

class DepositPutCashScreenViewController: ScreenViewController, DepositSuccessScreenViewControllerDelegate, ATMAndWalletViewControllerDelegate, AVAudioPlayerDelegate {

    weak var delegate: DepositPutCashScreenViewControllerDelegate?
    
    @IBOutlet weak var backButton: UIButton!
    
    @IBOutlet weak var okayButton: UIButton!
    
    var audioPlayer: AVAudioPlayer!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        okayButton.isEnabled = false
        atmAndWalletViewController?.delegate = self

        atmAndWalletViewController?.openMechanismLid()
    }
    
    func atmAndWalletViewControllerMechanismBanknotesDidChange() {
        okayButton.isEnabled = (atmAndWalletViewController?.mechanismBanknotes.isEmpty == false)
        backButton.isEnabled = (atmAndWalletViewController?.mechanismBanknotes.isEmpty == true)
    }
    
    @IBAction func back() {
        atmAndWalletViewController?.closeMechanismLid()
        delegate?.depositPutCashScreenViewControllerDidTapBack()
    }
    
    @IBAction func okay() {
        okayButton.isEnabled = false
        atmAndWalletViewController?.closeMechanismLid(completion: { [self] in
            let soundURL = Bundle.main.url(forResource: "ATMMechanism", withExtension: "m4a")!
            audioPlayer = try! AVAudioPlayer(contentsOf: soundURL)
            audioPlayer.delegate = self
            audioPlayer.play()
        })
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let depositSuccessScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "DepositSuccessScreenViewController") as! DepositSuccessScreenViewController
        depositSuccessScreenViewController.delegate = self
        screenNavigationController?.presentViewController(depositSuccessScreenViewController)
    }

    func depositSuccessScreenViewControllerDidTapOkay() {
        screenNavigationController?.dismissViewController()
        delegate?.unwindToMainScreen()
    }

}
