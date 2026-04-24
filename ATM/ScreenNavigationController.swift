//
//  ScreenNavigationController.swift
//  ATM
//
//  Created by Сергей Яковлев on 23.10.2025.
//

import UIKit

class ScreenNavigationController: UIViewController {

    var isModals: [Bool] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.clipsToBounds = true
    }
    
    func presentViewController(_ viewController: UIViewController, animated: Bool = false) {
        let lastViewController = children.last
        addChild(viewController)
        isModals.append(false)
        viewController.view.frame = view.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(viewController.view)
        if !animated {
            lastViewController?.view.center.x = -view.center.x
            viewController.didMove(toParent: self)
        } else {
            viewController.view.center.x = 3 * view.center.x
            UIView.animate(withDuration: 0.3, animations: { [self] in
                viewController.view.center.x = view.center.x
                lastViewController?.view.center.x = -view.center.x
            }, completion: { success in
                viewController.didMove(toParent: self)
            })
        }
    }
    
    private func _dismissViewController(animated: Bool) {
        let viewController = children.last!
        viewController.willMove(toParent: nil)
        let lastViewController = children.dropLast(1).last
        if !animated {
            lastViewController?.view.center.x = view.center.x
            viewController.view.removeFromSuperview()
            isModals.removeLast()
            viewController.removeFromParent()
        } else {
            UIView.animate(withDuration: 0.3, animations: { [self] in
                lastViewController?.view.center.x = view.center.x
                viewController.view.center.x = 3 * view.center.x
            }, completion: { [self] success in
                viewController.view.removeFromSuperview()
                isModals.removeLast()
                viewController.removeFromParent()
            })
        }
    }

    func presentViewControllerModally(_ viewController: UIViewController, animated: Bool = false) {
        addChild(viewController)
        isModals.append(true)
        let dimView = UIView()
        dimView.frame = view.bounds
        dimView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        dimView.backgroundColor = .black
        view.addSubview(dimView)
        viewController.view.frame = CGRectInset(view.bounds, 30, 30)
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        viewController.view.layer.cornerRadius = 10
        viewController.view.clipsToBounds = true
        view.addSubview(viewController.view)
        if !animated {
            dimView.alpha = 0.4
            viewController.didMove(toParent: self)
        } else {
            dimView.alpha = 0
            viewController.view.center.y = 3 * view.center.y
            UIView.animate(withDuration: 0.3, animations: { [self] in
                dimView.alpha = 0.4
                viewController.view.center.y = view.center.y
            }, completion: { success in
                viewController.didMove(toParent: self)
            })
        }
    }
    
    private func _dismissViewControllerModally(animated: Bool) {
        let viewController = children.last!
        viewController.willMove(toParent: nil)
        let dimView = view.subviews.dropLast(1).last!
        if !animated {
            viewController.view.removeFromSuperview()
            dimView.removeFromSuperview()
            isModals.removeLast()
            viewController.removeFromParent()
        } else {
            UIView.animate(withDuration: 0.3, animations: { [self] in
                viewController.view.center.y = 3 * view.center.y
                dimView.alpha = 0
            }, completion: { [self] success in
                viewController.view.removeFromSuperview()
                dimView.removeFromSuperview()
                isModals.removeLast()
                viewController.removeFromParent()
            })
        }
    }
    
    func dismissViewController(animated: Bool = false) {
        if isModals.last! {
            _dismissViewControllerModally(animated: animated)
        } else {
            _dismissViewController(animated: animated)
        }
    }
    
}
