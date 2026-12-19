//
//  ViewController.swift
//  PawHub
//
//  Created by Dias Kadyraly on 18.12.2026.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!

    private var allBreeds: [Breed] = []
    private var breeds: [Breed] = []

    private var searchText = ""
    private var selectedGroup: String?

    private var stateController: PawHubStateViewController?
    private var isLoading = false

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .clear

        navigationItem.backButtonDisplayMode = .minimal

        loadBreeds()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.setNavigationBarHidden(
            true,
            animated: animated
        )
    }

    private func loadBreeds() {
        guard !isLoading else { return }
        isLoading = true
        view.endEditing(true)

        stateController?.remove()
        stateController = PawHubStateViewController.show(
            in: self,
            identifier: "LoadingViewController"
        )

        Task { [weak self] in
            guard let self = self else { return }
            defer { self.isLoading = false }

            do {
                self.allBreeds = try await DogAPIService()
                    .fetchBreeds()

                self.applySearch()
                self.stateController?.remove()
                self.stateController = nil

                print("Loaded breeds:", self.allBreeds.count)

            } catch {
                self.stateController?.remove()
                self.stateController = PawHubStateViewController.show(
                    in: self,
                    identifier: "ErrorViewController",
                    onAction: { [weak self] in self?.loadBreeds() }
                )

                print("API Error:", error)
            }
        }
    }

    private func normalizedGroup(_ text: String) -> String {
        text.lowercased().filter { $0.isLetter }
    }

    private func applySearch() {

        breeds = allBreeds.filter { breed in

            let matchesSearch = searchText.isEmpty
                || breed.name.localizedCaseInsensitiveContains(
                    searchText
                )

            let matchesGroup: Bool

            if let selectedGroup = selectedGroup {

                matchesGroup = normalizedGroup(
                    breed.breedGroup ?? ""
                ) == normalizedGroup(selectedGroup)

            } else {
                matchesGroup = true
            }

            return matchesSearch && matchesGroup
        }

        tableView.reloadData()
    }

    @IBAction private func openFilters(_ sender: UIButton) {

        guard let filterVC = storyboard?
            .instantiateViewController(
                withIdentifier: "FilterViewController"
            ) as? FilterViewController else {
            return
        }

        filterVC.selectedGroup = selectedGroup

        filterVC.onApply = { [weak self] group in

            self?.selectedGroup = group
            self?.applySearch()
        }

        filterVC.modalPresentationStyle = .fullScreen

        present(filterVC, animated: true)
    }
}

// MARK: - UITableView

extension ViewController: UITableViewDataSource,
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

// MARK: - Search

extension ViewController: UISearchBarDelegate {

    func searchBar(
        _ searchBar: UISearchBar,
        textDidChange searchText: String
    ) {

        self.searchText = searchText
        applySearch()
    }

    func searchBarSearchButtonClicked(
        _ searchBar: UISearchBar
    ) {

        searchBar.resignFirstResponder()
    }
}
