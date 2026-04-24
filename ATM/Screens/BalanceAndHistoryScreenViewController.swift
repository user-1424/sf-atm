//
//  BalanceAndHistoryScreenViewController.swift
//  ATM
//
//  Created by Сергей Яковлев on 21.10.2025.
//

import UIKit

protocol BalanceAndHistoryScreenViewControllerDelegate: AnyObject {
    func balanceAndHistoryScreenViewControllerDidTapBack()
}

class BalanceAndHistoryScreenBalanceTableViewCell: UITableViewCell {
    
    @IBOutlet weak var amountLabel: UILabel!
    
}

class BalanceAndHistoryScreenTransactionTableViewCell: UITableViewCell {
    
    @IBOutlet weak var amountLabel: UILabel!
    
    @IBOutlet weak var descriptionLabel: UILabel!
    
}

class BalanceAndHistoryScreenViewController: ScreenViewController, UITableViewDataSource, UITableViewDelegate {

    var groupedTransactions = Dictionary(grouping: (model.client.transactions!.allObjects as! [Transaction]).sorted(by: { $0.time! > $1.time! }), by: { Calendar.current.startOfDay(for: $0.time!) }).sorted(by: { $0.key > $1.key })
    
    weak var delegate: BalanceAndHistoryScreenViewControllerDelegate?
    
    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.sectionHeaderTopPadding = 0
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    @IBAction func back() {
        delegate?.balanceAndHistoryScreenViewControllerDidTapBack()
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        1 + groupedTransactions.count
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 0
        } else {
            return UITableView.automaticDimension
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 0 {
            return nil
        } else {
            let headerView = UIView()
            headerView.backgroundColor = .white

            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.font = .systemFont(ofSize: 15)
            label.text = groupedTransactions[section - 1].key.formatted(date: .long, time: .omitted)
            headerView.addSubview(label)

            let separator = UIView()
            separator.translatesAutoresizingMaskIntoConstraints = false
            separator.backgroundColor = .black
            headerView.addSubview(separator)

            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
                label.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 10),
                label.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -10),
                separator.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
                separator.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
                separator.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -1),
                separator.bottomAnchor.constraint(equalTo: headerView.bottomAnchor)
            ])
            
            return headerView
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            1
        } else {
            groupedTransactions[section - 1].value.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "BalanceTableViewCell") as! BalanceAndHistoryScreenBalanceTableViewCell
            cell.amountLabel.text = "\(model.client.balance) ₽"
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionTableViewCell") as! BalanceAndHistoryScreenTransactionTableViewCell
            let transaction = groupedTransactions[indexPath.section - 1].value[indexPath.row]
            let amount = transaction.amount
            cell.amountLabel.text = (amount >= 0) ? "+\(amount) ₽" : "−\(-amount) ₽"
            cell.amountLabel.textColor = (amount >= 0) ? #colorLiteral(red: 0, green: 0.5603182912, blue: 0, alpha: 1) : #colorLiteral(red: 1, green: 0.1491314173, blue: 0, alpha: 1)
            cell.descriptionLabel.text = transaction.comment
            return cell
        }
    }

}
