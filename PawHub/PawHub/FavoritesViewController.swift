//
//  FavoritesViewController.swift
//  PawHub
//
//  Created by Dias Kadyraly on 19.12.2026.
//

import UIKit

class FavoritesViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!

    private var breeds: [Breed] = []
    private var emptyStateController: PawHubStateViewController?

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none

        navigationItem.backButtonDisplayMode = .minimal
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(
            true,
            animated: animated
        )

        breeds = FavoritesStore.shared.favorites

        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        if breeds.isEmpty {
            guard emptyStateController == nil else { return }
            emptyStateController = PawHubStateViewController.show(
                in: self,
                identifier: "EmptyFavoritesViewController",
                onAction: { [weak self] in
                    guard let tabBarController = self?.tabBarController else { return }
                    // Discover is the first tab in Main.storyboard.
                    (tabBarController.viewControllers?.first as? UINavigationController)?
                        .popToRootViewController(animated: false)
                    tabBarController.selectedIndex = 0
                }
            )
        } else {
            emptyStateController?.remove()
            emptyStateController = nil
        }
    }
}

// MARK: - UITableView

extension FavoritesViewController: UITableViewDataSource,
                                   UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return breeds.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "BreedCell",
            for: indexPath
        ) as? BreedTableViewCell else {
            return UITableViewCell()
        }

        cell.configure(with: breeds[indexPath.row])

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        guard let detailsVC = storyboard?
            .instantiateViewController(
                withIdentifier: "BreedDetailViewController"
            ) as? BreedDetailViewController else {
            return
        }

        detailsVC.breed = breeds[indexPath.row]
        detailsVC.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(
            detailsVC,
            animated: true
        )
    }
}
