//  PawHubStateViewController.swift
//  PawHub
//
//  Shared behavior for the three extra storyboard scenes.

import UIKit

final class PawHubStateViewController: UIViewController {
    @IBOutlet private weak var iconView: UIImageView!
    @IBOutlet private weak var actionButton: UIButton?

    var onAction: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        actionButton?.layer.cornerRadius = 14
        actionButton?.clipsToBounds = true
        iconView.isAccessibilityElement = false
        view.accessibilityViewIsModal = true

        if actionButton == nil && !UIAccessibility.isReduceMotionEnabled {
            let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotation.fromValue = 0
            rotation.toValue = CGFloat.pi * 2
            rotation.duration = 1
            rotation.repeatCount = .infinity
            iconView.layer.add(rotation, forKey: "loadingRotation")
        }
    }

    @IBAction private func actionTapped(_ sender: UIButton) {
        onAction?()
    }


    static func show(
        in parent: UIViewController,
        identifier: String,
        onAction: (() -> Void)? = nil
    ) -> PawHubStateViewController? {
        guard let storyboard = parent.storyboard,
              let state = storyboard.instantiateViewController(
                withIdentifier: identifier
              ) as? PawHubStateViewController else {
            return nil
        }

        state.onAction = onAction
        parent.addChild(state)
        let stateView = state.view!
        stateView.translatesAutoresizingMaskIntoConstraints = false
        parent.view.addSubview(stateView)

        NSLayoutConstraint.activate([
            stateView.topAnchor.constraint(equalTo: parent.view.topAnchor),
            stateView.bottomAnchor.constraint(equalTo: parent.view.bottomAnchor),
            stateView.leadingAnchor.constraint(equalTo: parent.view.leadingAnchor),
            stateView.trailingAnchor.constraint(equalTo: parent.view.trailingAnchor)
        ])

        state.didMove(toParent: parent)
        return state
    }

    func remove() {
        willMove(toParent: nil)
        iconView.layer.removeAllAnimations()
        view.removeFromSuperview()
        removeFromParent()
        onAction = nil
    }
}
