//
//  ScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 23.10.2025.
//

import UIKit

class ScreenViewController: UIViewController {

    weak var screenNavigationController: ScreenNavigationController? {
        var viewController: UIViewController? = self
        while true {
            viewController = viewController!.parent
            if viewController == nil {
                return nil
            }
            if viewController is ScreenNavigationController {
                return (viewController as! ScreenNavigationController)
            }
        }
    }
    
    weak var atmAndWalletViewController: ATMAndWalletViewController? {
        var viewController: UIViewController? = self
        while true {
            viewController = viewController!.parent
            if viewController == nil {
                return nil
            }
            if viewController is ATMAndWalletViewController {
                return (viewController as! ATMAndWalletViewController)
            }
        }
    }

}
