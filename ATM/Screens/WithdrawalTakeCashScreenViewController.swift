//
//  WithdrawalTakeCashScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit
import AVFoundation

protocol WithdrawalTakeCashScreenViewControllerDelegate: AnyObject {
    func withdrawalTakeCashScreenViewControllerDidTapOkay()
}

class WithdrawalTakeCashScreenViewController: ScreenViewController, ATMAndWalletViewControllerDelegate, AVAudioPlayerDelegate {

    var amount = 0
    
    weak var delegate: WithdrawalTakeCashScreenViewControllerDelegate?
    
    @IBOutlet weak var okayButton: UIButton!
    
    var audioPlayer: AVAudioPlayer!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        let (withdrawnBanknotes, remainingBanknotes) = Banknote.collect(amount, in: model.atm.banknotes)
        
        model.client.balance -= Int64(amount)
        model.atm.banknotes = remainingBanknotes
        model.wallet.banknotes += withdrawnBanknotes.reversed()
        
        let transaction = Transaction(context: model.context)
        transaction.time = Date()
        transaction.amount = Int64(-amount)
        transaction.comment = "Снятие наличных со счёта"
        model.client.addToTransactions(transaction)
        
        try! model.context.save()
        
        atmAndWalletViewController?.setMechanismBanknotes(withdrawnBanknotes.reversed())
        
        okayButton.isEnabled = false
        atmAndWalletViewController?.delegate = self
        
        let soundURL = Bundle.main.url(forResource: "ATMMechanism", withExtension: "m4a")!
        audioPlayer = try! AVAudioPlayer(contentsOf: soundURL)
        audioPlayer.delegate = self
        audioPlayer.play()
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        atmAndWalletViewController?.openMechanismLid()
    }
    
    func atmAndWalletViewControllerMechanismBanknotesDidChange() {
        okayButton.isEnabled = (atmAndWalletViewController?.mechanismBanknotes.isEmpty == true)
    }
            
    @IBAction func okay() {
        atmAndWalletViewController?.closeMechanismLid()
        delegate?.withdrawalTakeCashScreenViewControllerDidTapOkay()
    }
    
}
