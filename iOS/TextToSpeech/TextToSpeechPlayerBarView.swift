//
//  TextToSpeechPlayerBarView.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import UIKit

final class TextToSpeechPlayerBarView: UIView {

	private let skipBackwardButton = UIButton(type: .system)
	private let playPauseButton = UIButton(type: .system)
	private let skipForwardButton = UIButton(type: .system)
	private let queueButton = UIButton(type: .system)

	var onQueueTapped: (() -> Void)?

	private var isPlaying: Bool = false {
		didSet {
			updatePlayPauseButton()
		}
	}

	override init(frame: CGRect) {
		super.init(frame: frame)
		setupView()
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		setupView()
	}

	private func setupView() {
		backgroundColor = .clear

		// Skip backward button
		let backwardConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
		skipBackwardButton.setImage(UIImage(systemName: "backward.fill", withConfiguration: backwardConfig), for: .normal)
		skipBackwardButton.addTarget(self, action: #selector(skipBackwardTapped), for: .touchUpInside)
		addSubview(skipBackwardButton)

		// Play/pause button
		playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)
		updatePlayPauseButton()
		addSubview(playPauseButton)

		// Skip forward button
		let forwardConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
		skipForwardButton.setImage(UIImage(systemName: "forward.fill", withConfiguration: forwardConfig), for: .normal)
		skipForwardButton.addTarget(self, action: #selector(skipForwardTapped), for: .touchUpInside)
		addSubview(skipForwardButton)

		// Queue button
		let queueConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
		queueButton.setImage(UIImage(systemName: "list.bullet", withConfiguration: queueConfig), for: .normal)
		queueButton.addTarget(self, action: #selector(queueTapped), for: .touchUpInside)
		addSubview(queueButton)

		setupConstraints()
	}

	private func setupConstraints() {
		skipBackwardButton.translatesAutoresizingMaskIntoConstraints = false
		playPauseButton.translatesAutoresizingMaskIntoConstraints = false
		skipForwardButton.translatesAutoresizingMaskIntoConstraints = false
		queueButton.translatesAutoresizingMaskIntoConstraints = false

		NSLayoutConstraint.activate([
			// Play/pause button (center-left)
			playPauseButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
			playPauseButton.centerYAnchor.constraint(equalTo: centerYAnchor),
			playPauseButton.widthAnchor.constraint(equalToConstant: 32),
			playPauseButton.heightAnchor.constraint(equalToConstant: 32),

			// Skip backward button
			skipBackwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipBackwardButton.leadingAnchor.constraint(equalTo: playPauseButton.trailingAnchor, constant: 4),
			skipBackwardButton.widthAnchor.constraint(equalToConstant: 28),
			skipBackwardButton.heightAnchor.constraint(equalToConstant: 28),

			// Skip forward button
			skipForwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipForwardButton.leadingAnchor.constraint(equalTo: skipBackwardButton.trailingAnchor, constant: 4),
			skipForwardButton.widthAnchor.constraint(equalToConstant: 28),
			skipForwardButton.heightAnchor.constraint(equalToConstant: 28),

			// Queue button (right side)
			queueButton.centerYAnchor.constraint(equalTo: centerYAnchor),
			queueButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
			queueButton.widthAnchor.constraint(equalToConstant: 32),
			queueButton.heightAnchor.constraint(equalToConstant: 32),
		])
	}

	private func updatePlayPauseButton() {
		let symbolName = isPlaying ? "pause.fill" : "play.fill"
		let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
		playPauseButton.setImage(UIImage(systemName: symbolName, withConfiguration: config), for: .normal)
	}

	func updateState() {
		let manager = TextToSpeechManager.shared
		isPlaying = (manager.playbackState == .playing)

		// Enable/disable buttons based on queue state
		skipBackwardButton.isEnabled = manager.hasPrevious
		skipForwardButton.isEnabled = manager.hasNext
		playPauseButton.isEnabled = manager.queueCount > 0
		queueButton.isEnabled = manager.queueCount > 0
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

	@objc private func queueTapped() {
		onQueueTapped?()
	}
}
