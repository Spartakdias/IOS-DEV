//
//  BreedDetailViewController.swift
//  PawHub
//
//  Created by Dias Kadyraly on 18.12.2026.
//

import UIKit
import Kingfisher

class BreedDetailViewController: UIViewController {

    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var groupLabel: UILabel!

    @IBOutlet private weak var weightLabel: UILabel!
    @IBOutlet private weak var heightLabel: UILabel!
    @IBOutlet private weak var lifeSpanLabel: UILabel!

    @IBOutlet private weak var temperamentLabel: UILabel!
    @IBOutlet private weak var aboutLabel: UILabel!

    @IBOutlet private weak var heartButton: UIButton!
    @IBOutlet private weak var saveButton: UIButton!

    var breed: Breed?
    private var originalSaveConfiguration: UIButton.Configuration?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupAppearance()
        configure()
        updateFavoriteButtons()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.setNavigationBarHidden(
            false,
            animated: animated
        )

        updateFavoriteButtons()
    }

    private func setupAppearance() {

        photoImageView.layer.cornerRadius = 20
        photoImageView.clipsToBounds = true

        weightLabel.superview?.layer.cornerRadius = 12
        heightLabel.superview?.layer.cornerRadius = 12
        lifeSpanLabel.superview?.layer.cornerRadius = 12

        originalSaveConfiguration = saveButton.configuration
        saveButton.layer.cornerRadius = 14
        saveButton.clipsToBounds = true

        nameLabel.numberOfLines = 0
        temperamentLabel.numberOfLines = 0
        aboutLabel.numberOfLines = 0
    }

    private func configure() {

        guard let breed = breed else { return }

        nameLabel.text = breed.name
        groupLabel.text = breed.breedGroup ?? "Unknown group"

        weightLabel.text = breed.weight?.metric.map {
            "\($0) kg"
        } ?? "—"

        heightLabel.text = breed.height?.metric.map {
            "\($0) cm"
        } ?? "—"

        lifeSpanLabel.text = breed.lifeSpan ?? "—"

        temperamentLabel.text = breed.temperament?
            .replacingOccurrences(of: ", ", with: " • ")
            ?? "Not available"

        var description: [String] = []

        if let bredFor = breed.bredFor, !bredFor.isEmpty {
            description.append("Bred for: \(bredFor)")
        }

        if let origin = breed.origin, !origin.isEmpty {
            description.append("Origin: \(origin)")
        }

        aboutLabel.text = description.isEmpty
            ? "No additional information available."
            : description.joined(separator: "\n\n")

        photoImageView.kf.setImage(
            with: breed.imageURL,
            placeholder: UIImage(systemName: "pawprint.fill")
        )
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {

        guard let breed = breed else { return }

        FavoritesStore.shared.toggle(breed)
        updateFavoriteButtons()
    }

    private func updateFavoriteButtons() {

        guard let breed = breed else { return }

        let saved = FavoritesStore.shared.isFavorite(breed)

        let image = UIImage(
            systemName: saved ? "heart.fill" : "heart"
        )

        let title = saved
            ? "Remove from favorites"
            : "Save to favorites"

        if var config = heartButton.configuration {
            config.image = image
            heartButton.configuration = config
        } else {
            heartButton.setImage(image, for: .normal)
        }

        if saved {
            let accent = UIColor(red: 185 / 255, green: 77 / 255,
                                 blue: 36 / 255, alpha: 1)
            var config = UIButton.Configuration.plain()
            config.title = title
            config.image = nil
            config.baseForegroundColor = accent
            config.background.backgroundColor = .clear
            config.background.strokeColor = accent
            config.background.strokeWidth = 1.5
            config.background.cornerRadius = 14
            config.cornerStyle = .fixed
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
                attributes in
                var attributes = attributes
                attributes.font = .boldSystemFont(ofSize: 16)
                return attributes
            }
            saveButton.configuration = config
            if let savedIcon = UIImage(named: "SavedHeartIcon") {
                if var heartConfig = heartButton.configuration {
                    heartConfig.image = savedIcon
                    heartButton.configuration = heartConfig
                } else {
                    heartButton.setImage(savedIcon, for: .normal)
                }
            }
        } else if var config = originalSaveConfiguration {
            // Restore the exact original Storyboard appearance when unsaved.
            config.title = title
            config.image = image
            saveButton.configuration = config
        } else {
            saveButton.configuration = nil
            saveButton.setTitle(title, for: .normal)
            saveButton.setImage(image, for: .normal)
        }
    }
}
