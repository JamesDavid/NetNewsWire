//
//  TextToSpeechPlayerManager.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import UIKit

final class TextToSpeechPlayerManager {

	static let shared = TextToSpeechPlayerManager()

	private let playerBarView = TextToSpeechPlayerBarView(frame: .zero)
	private var topConstraint: NSLayoutConstraint?
	private weak var window: UIWindow?
	private var queueViewController: TextToSpeechQueueViewController?

	private init() {
		setupObservers()
	}

	deinit {
		NotificationCenter.default.removeObserver(self)
	}

	func setup(in window: UIWindow) {
		self.window = window

		// Add player bar to window
		playerBarView.translatesAutoresizingMaskIntoConstraints = false
		playerBarView.backgroundColor = .systemBackground
		playerBarView.layer.shadowColor = UIColor.black.cgColor
		playerBarView.layer.shadowOpacity = 0.2
		playerBarView.layer.shadowOffset = CGSize(width: 0, height: 2)
		playerBarView.layer.shadowRadius = 4
		playerBarView.onQueueTapped = { [weak self] in
			self?.showQueue()
		}
		window.addSubview(playerBarView)

		topConstraint = playerBarView.topAnchor.constraint(equalTo: window.safeAreaLayoutGuide.topAnchor, constant: -60)

		NSLayoutConstraint.activate([
			topConstraint!,
			playerBarView.leadingAnchor.constraint(equalTo: window.leadingAnchor),
			playerBarView.trailingAnchor.constraint(equalTo: window.trailingAnchor),
			playerBarView.heightAnchor.constraint(equalToConstant: 60),
		])

		// Initially hidden
		updateVisibility(animated: false)
	}

	private func setupObservers() {
		NotificationCenter.default.addObserver(
			self,
			selector: #selector(queueDidChange),
			name: .TextToSpeechQueueDidChange,
			object: nil
		)

		NotificationCenter.default.addObserver(
			self,
			selector: #selector(playbackStateDidChange),
			name: .TextToSpeechPlaybackStateDidChange,
			object: nil
		)

		NotificationCenter.default.addObserver(
			self,
			selector: #selector(didStartArticle),
			name: .TextToSpeechDidStartArticle,
			object: nil
		)
	}

	private func updateVisibility(animated: Bool = true) {
		let hasQueueItems = TextToSpeechManager.shared.queueCount > 0
		topConstraint?.constant = hasQueueItems ? 0 : -60

		if animated {
			UIView.animate(withDuration: 0.3) {
				self.window?.layoutIfNeeded()
			}
		} else {
			window?.layoutIfNeeded()
		}

		playerBarView.updateState()
	}

	private func showQueue() {
		guard let window = window,
			  let rootViewController = window.rootViewController else {
			return
		}

		// Create or reuse queue view controller
		if queueViewController == nil {
			queueViewController = TextToSpeechQueueViewController()
		}

		let navController = UINavigationController(rootViewController: queueViewController!)
		navController.modalPresentationStyle = .formSheet
		navController.isModalInPresentation = false

		// Add close button
		queueViewController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
			barButtonSystemItem: .close,
			target: self,
			action: #selector(closeQueue)
		)

		rootViewController.present(navController, animated: true)
	}

	@objc private func closeQueue() {
		queueViewController?.dismiss(animated: true)
	}

	@objc private func queueDidChange() {
		updateVisibility()
	}

	@objc private func playbackStateDidChange() {
		playerBarView.updateState()
		updateVisibility()
	}

	@objc private func didStartArticle() {
		playerBarView.updateState()
	}
}
