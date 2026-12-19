//
//  BreedTableViewCell.swift
//  PawHub
//
//  Created by Dias Kadyraly on 18.12.2026.
//

import UIKit
import Kingfisher

class BreedTableViewCell: UITableViewCell {
    @IBOutlet private weak var breedImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var groupLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        breedImageView.kf.cancelDownloadTask()
        breedImageView.image = nil
    }

    func configure(with breed: Breed) {

        nameLabel.text = breed.name
        groupLabel.text = breed.breedGroup ?? "Unknown group"

        breedImageView.kf.setImage(
            with: breed.imageURL,
            placeholder: UIImage(systemName: "pawprint.fill")
        )
    }
}
