//
//  TextToSpeechMiniPlayerViewController.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import UIKit

final class TextToSpeechMiniPlayerViewController: UIViewController {

	static let shared = TextToSpeechMiniPlayerViewController()

	private let containerView = UIView()
	private let titleLabel = UILabel()
	private let queueLabel = UILabel()
	private let playPauseButton = UIButton(type: .system)
	private let skipForwardButton = UIButton(type: .system)
	private let skipBackwardButton = UIButton(type: .system)
	private let closeButton = UIButton(type: .system)

	private var bottomConstraint: NSLayoutConstraint?

	var isPlaying: Bool = false {
		didSet {
			updatePlayPauseButton()
		}
	}

	private init() {
		super.init(nibName: nil, bundle: nil)
		setupObservers()
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewDidLoad() {
		super.viewDidLoad()
		setupView()
	}

	deinit {
		NotificationCenter.default.removeObserver(self)
	}

	private func setupView() {
		// Container view
		containerView.backgroundColor = .systemBackground
		containerView.layer.cornerRadius = 12
		containerView.layer.shadowColor = UIColor.black.cgColor
		containerView.layer.shadowOpacity = 0.3
		containerView.layer.shadowOffset = CGSize(width: 0, height: -2)
		containerView.layer.shadowRadius = 8
		view.addSubview(containerView)

		// Title label
		titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
		titleLabel.textColor = .label
		titleLabel.textAlignment = .center
		titleLabel.numberOfLines = 1
		containerView.addSubview(titleLabel)

		// Queue label
		queueLabel.font = .systemFont(ofSize: 12)
		queueLabel.textColor = .secondaryLabel
		queueLabel.textAlignment = .center
		queueLabel.numberOfLines = 1
		containerView.addSubview(queueLabel)

		// Close button
		closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
		closeButton.tintColor = .secondaryLabel
		closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
		containerView.addSubview(closeButton)

		// Skip backward button
		skipBackwardButton.setImage(UIImage(systemName: "backward.fill"), for: .normal)
		skipBackwardButton.addTarget(self, action: #selector(skipBackwardTapped), for: .touchUpInside)
		containerView.addSubview(skipBackwardButton)

		// Play/pause button
		updatePlayPauseButton()
		playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)
		containerView.addSubview(playPauseButton)

		// Skip forward button
		skipForwardButton.setImage(UIImage(systemName: "forward.fill"), for: .normal)
		skipForwardButton.addTarget(self, action: #selector(skipForwardTapped), for: .touchUpInside)
		containerView.addSubview(skipForwardButton)

		setupConstraints()
	}

	private func setupConstraints() {
		containerView.translatesAutoresizingMaskIntoConstraints = false
		titleLabel.translatesAutoresizingMaskIntoConstraints = false
		queueLabel.translatesAutoresizingMaskIntoConstraints = false
		closeButton.translatesAutoresizingMaskIntoConstraints = false
		skipBackwardButton.translatesAutoresizingMaskIntoConstraints = false
		playPauseButton.translatesAutoresizingMaskIntoConstraints = false
		skipForwardButton.translatesAutoresizingMaskIntoConstraints = false

		bottomConstraint = containerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 200)

		NSLayoutConstraint.activate([
			// Container view
			containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
			containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
			bottomConstraint!,
			containerView.heightAnchor.constraint(equalToConstant: 100),

			// Close button
			closeButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
			closeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
			closeButton.widthAnchor.constraint(equalToConstant: 24),
			closeButton.heightAnchor.constraint(equalToConstant: 24),

			// Title label
			titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
			titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
			titleLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),

			// Queue label
			queueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
			queueLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
			queueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),

			// Play/pause button
			playPauseButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
			playPauseButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12),
			playPauseButton.widthAnchor.constraint(equalToConstant: 44),
			playPauseButton.heightAnchor.constraint(equalToConstant: 44),

			// Skip backward button
			skipBackwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipBackwardButton.trailingAnchor.constraint(equalTo: playPauseButton.leadingAnchor, constant: -24),
			skipBackwardButton.widthAnchor.constraint(equalToConstant: 36),
			skipBackwardButton.heightAnchor.constraint(equalToConstant: 36),

			// Skip forward button
			skipForwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipForwardButton.leadingAnchor.constraint(equalTo: playPauseButton.trailingAnchor, constant: 24),
			skipForwardButton.widthAnchor.constraint(equalToConstant: 36),
			skipForwardButton.heightAnchor.constraint(equalToConstant: 36),
		])
	}

	private func setupObservers() {
		NotificationCenter.default.addObserver(
			self,
			selector: #selector(playbackStateDidChange),
			name: .TextToSpeechPlaybackStateDidChange,
			object: nil
		)

		NotificationCenter.default.addObserver(
			self,
			selector: #selector(queueDidChange),
			name: .TextToSpeechQueueDidChange,
			object: nil
		)

		NotificationCenter.default.addObserver(
			self,
			selector: #selector(didStartArticle),
			name: .TextToSpeechDidStartArticle,
			object: nil
		)
	}

	private func show() {
		guard parent == nil else {
			// Already showing, just update UI
			updateUI()
			return
		}

		// Find the key window's root view controller
		guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
			  let window = windowScene.windows.first,
			  let rootViewController = window.rootViewController else {
			return
		}

		rootViewController.addChild(self)
		rootViewController.view.addSubview(view)
		view.translatesAutoresizingMaskIntoConstraints = false

		NSLayoutConstraint.activate([
			view.leadingAnchor.constraint(equalTo: rootViewController.view.leadingAnchor),
			view.trailingAnchor.constraint(equalTo: rootViewController.view.trailingAnchor),
			view.topAnchor.constraint(equalTo: rootViewController.view.topAnchor),
			view.bottomAnchor.constraint(equalTo: rootViewController.view.bottomAnchor),
		])

		didMove(toParent: rootViewController)

		// Load the view if needed
		loadViewIfNeeded()

		updateUI()
		animateIn()
	}

	func hide() {
		animateOut { [weak self] in
			self?.willMove(toParent: nil)
			self?.view.removeFromSuperview()
			self?.removeFromParent()
		}
	}

	private func animateIn() {
		bottomConstraint?.constant = -16
		UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
			self.view.layoutIfNeeded()
		}
	}

	private func animateOut(completion: @escaping () -> Void) {
		bottomConstraint?.constant = 200
		UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseIn, animations: {
			self.view.layoutIfNeeded()
		}, completion: { _ in
			completion()
		})
	}

	private func updateUI() {
		let manager = TextToSpeechManager.shared

		// Update play/pause state
		isPlaying = (manager.playbackState == .playing)

		// Update article title
		if let currentItem = manager.currentQueueItem {
			titleLabel.text = currentItem.title ?? "Untitled Article"
		} else {
			titleLabel.text = "No article"
		}

		// Update queue info
		let queueCount = manager.queueCount
		if queueCount > 0 {
			queueLabel.text = "\(queueCount) article\(queueCount == 1 ? "" : "s") in queue"
		} else {
			queueLabel.text = "Queue empty"
		}
	}

	private func updatePlayPauseButton() {
		let symbolName = isPlaying ? "pause.fill" : "play.fill"
		playPauseButton.setImage(UIImage(systemName: symbolName), for: .normal)
	}

	@objc private func playPauseTapped() {
		TextToSpeechManager.shared.togglePlayPause()
	}

	@objc private func skipForwardTapped() {
		TextToSpeechManager.shared.skipToNext()
	}

	@objc private func skipBackwardTapped() {
		TextToSpeechManager.shared.skipToPrevious()
	}

	@objc private func closeTapped() {
		TextToSpeechManager.shared.clearQueue()
		hide()
	}

	@objc private func playbackStateDidChange() {
		updateUI()

		// Hide mini player when playback stops and queue is empty
		let manager = TextToSpeechManager.shared
		if manager.playbackState == .stopped && manager.queueCount == 0 {
			hide()
		} else if manager.playbackState != .stopped {
			show()
		}
	}

	@objc private func queueDidChange() {
		updateUI()

		// Show mini player when items are added
		if TextToSpeechManager.shared.queueCount > 0 {
			show()
		}
	}

	@objc private func didStartArticle() {
		updateUI()
	}
}
