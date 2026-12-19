//
//  FilterViewController.swift
//  PawHub
//
//  Created by Dias Kadyraly on 19.12.2026.
//

import UIKit

class FilterViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!

    var selectedGroup: String?
    var onApply: ((String?) -> Void)?

    private let groups = [
        "All breeds",
        "Sporting",
        "Working",
        "Hound",
        "Terrier",
        "Toy",
        "Non-sporting",
        "Herding"
    ]

    private let accentColor = UIColor(
        red: 185 / 255,
        green: 77 / 255,
        blue: 36 / 255,
        alpha: 1
    )

    private let selectedColor = UIColor(
        red: 245 / 255,
        green: 228 / 255,
        blue: 216 / 255,
        alpha: 1
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = 60
        tableView.estimatedRowHeight = 0
        tableView.showsVerticalScrollIndicator = false
    }

    @IBAction private func cancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIButton) {
        onApply?(selectedGroup)
        dismiss(animated: true)
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        selectedGroup = nil
        tableView.reloadData()
    }
}

// MARK: - UITableView

extension FilterViewController: UITableViewDataSource,
                                UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return groups.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "FilterCell",
            for: indexPath
        )

        let group = groups[indexPath.row]

        let isSelected = indexPath.row == 0
            ? selectedGroup == nil
            : selectedGroup == group

        cell.selectionStyle = .none
        cell.backgroundColor = .clear

        var content = UIListContentConfiguration.cell()

        content.text = group
        content.textProperties.font = .systemFont(
            ofSize: 16,
            weight: isSelected ? .semibold : .regular
        )

        content.textProperties.color = isSelected
            ? accentColor
            : .label

        cell.contentConfiguration = content

        var background = UIBackgroundConfiguration.clear()

        background.backgroundColor = isSelected
            ? selectedColor
            : .white

        background.cornerRadius = 12

        background.backgroundInsets = NSDirectionalEdgeInsets(
            top: 6,
            leading: 0,
            bottom: 6,
            trailing: 0
        )

        cell.backgroundConfiguration = background

        let icon = UIImageView(
            image: UIImage(
                systemName: isSelected
                    ? "largecircle.fill.circle"
                    : "circle"
            )
        )

        icon.frame = CGRect(
            x: 0,
            y: 0,
            width: 22,
            height: 22
        )

        icon.contentMode = .scaleAspectFit
        icon.tintColor = isSelected ? accentColor : .gray

        cell.accessoryView = icon

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        selectedGroup = indexPath.row == 0
            ? nil
            : groups[indexPath.row]

        tableView.deselectRow(
            at: indexPath,
            animated: false
        )

        tableView.reloadData()
    }
}
