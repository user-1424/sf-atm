//
//  ATMAndWalletViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 13.10.2025.
//

import UIKit
import AVFoundation

// Written by Google Gemini
class PassThroughView: UIView {
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        for subview in subviews {
            if subview.isUserInteractionEnabled && subview.point(inside: convert(point, to: subview), with: event) {
                return true
            }
        }
        return false
    }
    
}

protocol ATMAndWalletViewControllerDelegate: AnyObject {
    func atmAndWalletViewControllerMechanismBanknotesDidChange()
}

class ATMAndWalletViewController: UIViewController, EnterPINScreenViewControllerDelegate {
    
    weak var delegate: ATMAndWalletViewControllerDelegate?
    
    private(set) var mechanismBanknotes: [Banknote] = [] {
        didSet {
            delegate?.atmAndWalletViewControllerMechanismBanknotesDidChange()
        }
    }
    private(set) var walletBanknotes: [Banknote] = []
    
    var screenNavigationController: ScreenNavigationController!
    
    var banknoteWidth = 0.0
    var banknoteHeight = 0.0
    var banknoteOffset = 0.0

    var cardHeight = 0.0
    
    var cardReceiverCenterY = 0.0
    
    var mechanismBanknotesView: UIView!
    var mechanismBanknoteCenterY: CGFloat = 0
    
    var mechanismLidView: UIView!
    var mechanismLidOpen = false

    var walletBanknotesView: UIView!
    var walletBanknoteCenterY: CGFloat = 0
    
    var audioPlayer: AVAudioPlayer!
    
    var cardView: UIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        walletBanknotes = model.wallet.banknotes
        
        let atmBackView = UIView()
        atmBackView.frame = view.bounds
        atmBackView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        let atmBackGradientLayer = CAGradientLayer()
        atmBackGradientLayer.colors = [#colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1).cgColor, #colorLiteral(red: 0.7, green: 0.7, blue: 0.7, alpha: 1).cgColor]
        atmBackGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        atmBackGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        atmBackGradientLayer.frame = atmBackView.bounds
        atmBackView.layer.insertSublayer(atmBackGradientLayer, at: 0)
        view.addSubview(atmBackView)
        
        let screenWidth = view.bounds.size.width - 60
        let screenHeight = round(screenWidth * 3 / 4)
        
        let displayView = UIView()
        displayView.frame = CGRect(x: (view.bounds.size.width - screenWidth - 20) / 2, y: 70, width: screenWidth + 20, height: screenHeight + 20)
        displayView.backgroundColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        displayView.layer.cornerRadius = 5
        view.addSubview(displayView)
        
        let screenView = UIView()
        screenView.frame = CGRect(x: (view.bounds.size.width - screenWidth) / 2, y: 80, width: screenWidth, height: screenHeight)
        screenView.clipsToBounds = true
        view.addSubview(screenView)
        
        screenNavigationController = ScreenNavigationController()
        addChild(screenNavigationController)
        screenNavigationController.view.frame = screenView.bounds
        screenNavigationController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        screenView.addSubview(screenNavigationController.view)
        screenNavigationController.didMove(toParent: self)
        
        let welcomeScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "WelcomeScreenViewController") as! WelcomeScreenViewController
        screenNavigationController.presentViewController(welcomeScreenViewController)
        
        banknoteWidth = view.bounds.size.width - 120
        banknoteHeight = round(banknoteWidth * 65 / 150)
        banknoteOffset = 3
        
        let cardWidth = round(banknoteWidth / 3)
        cardHeight = round(cardWidth / 315 * 500)

        let mechanismBanknoteTopY = view.bounds.size.height - 300
        
        let mechanismBackView = UIView()
        mechanismBackView.frame = CGRect(x: (view.bounds.size.width - banknoteWidth - 40) / 2, y: mechanismBanknoteTopY - 40, width: banknoteWidth + 40, height: banknoteHeight + 50)
        mechanismBackView.backgroundColor = #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1)
        mechanismBackView.layer.cornerRadius = 5
        mechanismBackView.clipsToBounds = true
        view.addSubview(mechanismBackView)
        
        let mechanismBackHolderView = UIView()
        mechanismBackHolderView.frame = CGRect(x: 0, y: banknoteHeight + 40, width: banknoteWidth + 40, height: 10)
        mechanismBackHolderView.backgroundColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        mechanismBackView.addSubview(mechanismBackHolderView)
        
        cardReceiverCenterY = (displayView.frame.maxY + mechanismBackView.frame.minY) / 2
        
        let cardReceiverView = UIView()
        cardReceiverView.frame = CGRect(x: view.bounds.size.width - cardWidth - 60, y: cardReceiverCenterY - 10, width: cardWidth + 20, height: 20)
        cardReceiverView.backgroundColor = #colorLiteral(red: 0.501960814, green: 0.501960814, blue: 0.501960814, alpha: 1)
        cardReceiverView.layer.cornerRadius = 10
        view.addSubview(cardReceiverView)
        
        let cardReceiverSlotView = UIView()
        cardReceiverSlotView.frame = CGRect(x: view.bounds.size.width - cardWidth - 52, y: cardReceiverCenterY - 2, width: cardWidth + 4, height: 4)
        cardReceiverSlotView.backgroundColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        cardReceiverSlotView.layer.cornerRadius = 2
        view.addSubview(cardReceiverSlotView)
        
        mechanismBanknotesView = PassThroughView()
        mechanismBanknotesView.frame = view.bounds
        mechanismBanknotesView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(mechanismBanknotesView)
        
        mechanismBanknoteCenterY = mechanismBanknoteTopY + banknoteHeight / 2
        
        let mechanismFrontView = PassThroughView()
        mechanismFrontView.frame = CGRect(x: (view.bounds.size.width - banknoteWidth - 40) / 2, y: mechanismBanknoteTopY - 40, width: banknoteWidth + 40, height: banknoteHeight + 50)
        mechanismFrontView.layer.cornerRadius = 5
        mechanismFrontView.clipsToBounds = true
        view.addSubview(mechanismFrontView)
        
        mechanismLidView = UIView()
        mechanismLidView.frame = mechanismFrontView.bounds
        let mechanismLidGradientLayer = CAGradientLayer()
        mechanismLidGradientLayer.colors = [#colorLiteral(red: 0.8, green: 0.8, blue: 0.8, alpha: 1).cgColor, #colorLiteral(red: 0.8, green: 0.8, blue: 0.8, alpha: 1).cgColor]
        mechanismLidGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        mechanismLidGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        mechanismLidGradientLayer.frame = mechanismLidView.bounds
        mechanismLidView.layer.insertSublayer(mechanismLidGradientLayer, at: 0)
        mechanismFrontView.addSubview(mechanismLidView)
        
        let symbolWidth = 50.0
        let symbolHeight = round(symbolWidth * 107 / 219)
        
        let mechanismLidSymbolView = UIImageView()
        mechanismLidSymbolView.image = UIImage(named: "CashSymbol")
        mechanismLidSymbolView.frame = CGRect(x: (mechanismLidView.bounds.size.width - symbolWidth) / 2, y: (mechanismLidView.bounds.size.height - symbolHeight) / 2, width: symbolWidth, height: symbolHeight)
        mechanismLidSymbolView.alpha = 0.5
        mechanismLidView.addSubview(mechanismLidSymbolView)

        let walletBanknoteTopY = view.bounds.size.height - 90
        
        let walletBackView = UIView()
        walletBackView.frame = CGRect(x: (view.bounds.size.width - banknoteWidth - 40) / 2, y: walletBanknoteTopY - 10, width: banknoteWidth + 40, height: banknoteHeight + 20)
        walletBackView.backgroundColor = #colorLiteral(red: 0.4265811443, green: 0.2294559181, blue: 0.05499433726, alpha: 1)
        walletBackView.layer.cornerRadius = 10
        walletBackView.layer.shadowOpacity = 0.5
        walletBackView.layer.shadowOffset = CGSize(width: 0, height: 10)
        walletBackView.layer.shadowRadius = 20
        view.addSubview(walletBackView)
        
        walletBanknotesView = PassThroughView()
        walletBanknotesView.frame = view.bounds
        walletBanknotesView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(walletBanknotesView)
        
        walletBanknoteCenterY = walletBanknoteTopY + banknoteHeight / 2
        placeBanknoteViews(walletBanknotes, in: walletBanknotesView, at: walletBanknoteCenterY)

        let cardContainerView = PassThroughView()
        cardContainerView.frame = view.bounds
        cardContainerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(cardContainerView)

        let cardContainerMaskView = UIView()
        cardContainerMaskView.frame = CGRect(x: 0, y: cardReceiverCenterY, width: view.bounds.size.width, height: view.bounds.size.height - cardReceiverCenterY)
        cardContainerMaskView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        cardContainerMaskView.backgroundColor = .black
        cardContainerView.mask = cardContainerMaskView
        
        cardView = UIImageView()
        cardView.frame = CGRect(x: (view.bounds.size.width + banknoteWidth + 20) / 2 - cardWidth, y: walletBanknoteTopY + banknoteHeight - cardHeight, width: cardWidth, height: cardHeight)
        cardView.image = UIImage(named: "CardBlack")
        cardView.layer.shadowOpacity = 0.25
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 1
        cardView.isUserInteractionEnabled = true
        cardView.gestureRecognizers = [UIPanGestureRecognizer(target: self, action: #selector(cardPan))]
        cardContainerView.addSubview(cardView)
        
        cardOldCenterY = cardView.center.y
        
        let walletFrontView = UIView()
        walletFrontView.frame = CGRect(x: (view.bounds.size.width - banknoteWidth - 40) / 2, y: walletBanknoteTopY + 40, width: banknoteWidth + 40, height: banknoteHeight - 30)
        walletFrontView.backgroundColor = #colorLiteral(red: 0.5898478627, green: 0.3112404943, blue: 0.04887767881, alpha: 1)
        walletFrontView.layer.shadowOpacity = 0.1
        walletFrontView.layer.shadowOffset = CGSize(width: 0, height: -1)
        walletFrontView.layer.shadowRadius = 0
        view.addSubview(walletFrontView)

    }
    
    func placeBanknoteViews(_ banknotes: [Banknote], in view: UIView, at centerY: CGFloat) {
        for (index, banknote) in banknotes.reversed().enumerated() {
            let banknoteView = UIImageView()
            banknoteView.frame = CGRect(x: (view.bounds.size.width - banknoteWidth) / 2, y: centerY - banknoteHeight / 2 + banknoteOffset * CGFloat(index - (banknotes.count - 1)), width: banknoteWidth, height: banknoteHeight)
            banknoteView.image = UIImage(named: "\(banknote.rawValue)")
            banknoteView.tag = banknote.rawValue
            banknoteView.layer.shadowOpacity = 0.1
            banknoteView.layer.shadowOffset = CGSize(width: 0, height: -1)
            banknoteView.layer.shadowRadius = 0
            banknoteView.isUserInteractionEnabled = true
            banknoteView.gestureRecognizers = [UIPanGestureRecognizer(target: self, action: #selector(banknotePan))]
            view.addSubview(banknoteView)
        }
    }
    
    func removeBanknoteViews(from view: UIView) {
        view.subviews.forEach { $0.removeFromSuperview() }
    }
    
    func updateBanknotes() {
        mechanismBanknotes = mechanismBanknotesView.subviews.reversed().compactMap { Banknote(rawValue: $0.tag) }
        walletBanknotes = walletBanknotesView.subviews.reversed().compactMap { Banknote(rawValue: $0.tag) }
        
        model.wallet.banknotes = walletBanknotes + mechanismBanknotes
        try! model.context.save()
    }
    
    func setMechanismBanknotes(_ banknotes: [Banknote]) {
        mechanismBanknotes = banknotes
        removeBanknoteViews(from: mechanismBanknotesView)
        placeBanknoteViews(banknotes, in: mechanismBanknotesView, at: mechanismBanknoteCenterY)
    }
        
    func openMechanismLid(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.5, delay: 0, options: [.curveLinear], animations: { [self] in
            mechanismLidView.center.y = -mechanismLidView.bounds.size.height / 2
        }, completion: { [self] success in
            mechanismLidOpen = true
            completion?()
        })
    }
    
    func closeMechanismLid(completion: (() -> Void)? = nil) {
        mechanismLidOpen = false
        UIView.animate(withDuration: 0.5, delay: 0, options: [.curveLinear], animations: { [self] in
            mechanismLidView.center.y = mechanismLidView.bounds.size.height / 2
        }, completion: { success in
            completion?()
        })
    }

    func didInsertCard() {
        let enterPINScreenViewController = UIStoryboard(name: "Screens", bundle: nil).instantiateViewController(withIdentifier: "EnterPINScreenViewController") as! EnterPINScreenViewController
        enterPINScreenViewController.delegate = self
        screenNavigationController.presentViewController(enterPINScreenViewController)
    }
    
    func enterPINScreenViewControllerDidTapExit() {
        screenNavigationController.dismissViewController()
        UIView.animate(withDuration: 0.5, delay: 0, options: [.curveLinear], animations: { [self] in
            cardView.center.y = cardReceiverCenterY + cardHeight / 2 - 20 + 1
        }, completion: { [self] success in
            cardView.isUserInteractionEnabled = true
            cardIsInserted = false
        })
    }
        
    var cardOldCenterY: CGFloat = 0
    var cardIsInserted: Bool = false
    
    @objc func cardPan(_ gestureRecognizer: UIPanGestureRecognizer) {
        let view = gestureRecognizer.view!
        switch gestureRecognizer.state {
            
        case .began:
            gestureRecognizer.setTranslation(view.center, in: self.view)
            mechanismBanknotesView.subviews.forEach { $0.isUserInteractionEnabled = false }
            walletBanknotesView.subviews.forEach { $0.isUserInteractionEnabled = false }

        case .changed:
            let centerY = gestureRecognizer.translation(in: self.view).y
            view.center.y = (centerY <= cardOldCenterY) ? centerY : cardOldCenterY
            if centerY - cardHeight / 2 <= cardReceiverCenterY - 20 {
                cardIsInserted = true
                cardView.isUserInteractionEnabled = false
                UIView.animate(withDuration: 0.5, delay: 0, options: [.curveLinear], animations: { [self] in
                    view.center.y = cardReceiverCenterY - cardHeight / 2
                }, completion: { [self] success in
                    didInsertCard()
                })
                mechanismBanknotesView.subviews.forEach { $0.isUserInteractionEnabled = true }
                walletBanknotesView.subviews.forEach { $0.isUserInteractionEnabled = true }
                gestureRecognizer.state = .cancelled
            }

        case .ended:
            let distance = cardOldCenterY - view.center.y
            let duration = sqrt(2 * distance / 10000)
            UIView.animate(withDuration: duration, delay: 0, options: [.curveEaseIn], animations: { [self] in
                view.center.y = cardOldCenterY
            })
            mechanismBanknotesView.subviews.forEach { $0.isUserInteractionEnabled = true }
            walletBanknotesView.subviews.forEach { $0.isUserInteractionEnabled = true }

        default:
            break
            
        }
    }
    
    var banknoteOldCenterY: CGFloat = 0
    var banknoteLockZ = true
    
    @objc func banknotePan(_ gestureRecognizer: UIPanGestureRecognizer) {
        let view = gestureRecognizer.view!
        switch gestureRecognizer.state {
            
        case .began:
            gestureRecognizer.setTranslation(view.center, in: self.view)
            banknoteOldCenterY = view.center.y
            banknoteLockZ = true
            mechanismBanknotesView.subviews.forEach { if ($0 != view) { $0.isUserInteractionEnabled = false } }
            walletBanknotesView.subviews.forEach { if ($0 != view) { $0.isUserInteractionEnabled = false } }
            cardView.isUserInteractionEnabled = false

        case .changed:
            let centerY = gestureRecognizer.translation(in: self.view).y
            if banknoteLockZ {
                if mechanismBanknotesView.subviews.contains(view) && mechanismBanknotesView.subviews.firstIndex(of: view)! == mechanismBanknotesView.subviews.count - 1 {
                    banknoteLockZ = false
                } else if walletBanknotesView.subviews.contains(view) && walletBanknotesView.subviews.firstIndex(of: view)! == walletBanknotesView.subviews.count - 1 {
                    banknoteLockZ = false
                } else {
                    banknoteLockZ = (centerY > banknoteOldCenterY + banknoteOffset - banknoteHeight)
                }
            }
            if banknoteLockZ {
                view.center.y = (centerY <= banknoteOldCenterY) ? centerY : banknoteOldCenterY
            } else {
                if centerY <= mechanismBanknoteCenterY && mechanismLidOpen {

                    mechanismBanknotesView.addSubview(view)
                    var index = (mechanismBanknotesView.subviews.count - 1) + Int(ceil((centerY - mechanismBanknoteCenterY + banknoteHeight) / banknoteOffset)) - 1
                    index = min(max(index, 0), mechanismBanknotesView.subviews.count - 1)
                    mechanismBanknotesView.insertSubview(view, at: index)
                    banknoteOldCenterY = mechanismBanknoteCenterY - banknoteOffset * CGFloat((mechanismBanknotesView.subviews.count - 1) - index)

                } else {

                    walletBanknotesView.addSubview(view)
                    var index = (walletBanknotesView.subviews.count - 1) + Int(ceil((centerY - walletBanknoteCenterY + banknoteHeight) / banknoteOffset)) - 1
                    index = min(max(index, 0), walletBanknotesView.subviews.count - 1)
                    walletBanknotesView.insertSubview(view, at: index)
                    banknoteOldCenterY = walletBanknoteCenterY - banknoteOffset * CGFloat((walletBanknotesView.subviews.count - 1) - index)

                }
                view.center.y = (centerY <= walletBanknoteCenterY) ? centerY : walletBanknoteCenterY

                UIView.animate(withDuration: 0.1, animations: { [self] in
                    for index in 0..<mechanismBanknotesView.subviews.count where mechanismBanknotesView.subviews[index] != view {
                        mechanismBanknotesView.subviews[index].center.y = mechanismBanknoteCenterY - banknoteOffset * CGFloat((mechanismBanknotesView.subviews.count - 1) - index)
                    }
                    for index in 0..<walletBanknotesView.subviews.count where walletBanknotesView.subviews[index] != view {
                        walletBanknotesView.subviews[index].center.y = walletBanknoteCenterY - banknoteOffset * CGFloat((walletBanknotesView.subviews.count - 1) - index)
                    }
                })
            }
            
        case .ended:
            let distance = banknoteOldCenterY - view.center.y
            let duration = sqrt(2 * distance / 10000)
            UIView.animate(withDuration: duration, delay: 0, options: [.curveEaseIn], animations: { [self] in
                view.center.y = banknoteOldCenterY
            }, completion: { [self] success in
                updateBanknotes()
            })
            mechanismBanknotesView.subviews.forEach { if ($0 != view) { $0.isUserInteractionEnabled = true } }
            walletBanknotesView.subviews.forEach { if ($0 != view) { $0.isUserInteractionEnabled = true } }
            if !cardIsInserted { cardView.isUserInteractionEnabled = true }

        default:
            break
            
        }
    }
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            let soundURL = Bundle.main.url(forResource: "ATMAlarm", withExtension: "m4a")!
            audioPlayer = try! AVAudioPlayer(contentsOf: soundURL)
            audioPlayer.play()
        }
    }

}
