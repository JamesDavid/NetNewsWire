//
//  TextToSpeechPlayerToolbarView.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import AppKit

final class TextToSpeechPlayerToolbarView: NSView {

	private let skipBackwardButton = NSButton()
	private let playPauseButton = NSButton()
	private let skipForwardButton = NSButton()
	private let titleLabel = NSTextField(labelWithString: "")

	var isPlaying: Bool = false {
		didSet {
			updatePlayPauseButton()
		}
	}

	var articleTitle: String? {
		didSet {
			titleLabel.stringValue = articleTitle ?? ""
			titleLabel.isHidden = articleTitle == nil
		}
	}

	override init(frame frameRect: NSRect) {
		super.init(frame: frameRect)
		setupView()
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		setupView()
	}

	private func setupView() {
		// Skip backward button
		skipBackwardButton.image = NSImage(systemSymbolName: "backward.fill", accessibilityDescription: "Previous")
		skipBackwardButton.isBordered = false
		skipBackwardButton.bezelStyle = .texturedSquare
		skipBackwardButton.target = self
		skipBackwardButton.action = #selector(skipBackwardTapped)
		addSubview(skipBackwardButton)

		// Play/pause button
		playPauseButton.isBordered = false
		playPauseButton.bezelStyle = .texturedSquare
		playPauseButton.target = self
		playPauseButton.action = #selector(playPauseTapped)
		updatePlayPauseButton()
		addSubview(playPauseButton)

		// Skip forward button
		skipForwardButton.image = NSImage(systemSymbolName: "forward.fill", accessibilityDescription: "Next")
		skipForwardButton.isBordered = false
		skipForwardButton.bezelStyle = .texturedSquare
		skipForwardButton.target = self
		skipForwardButton.action = #selector(skipForwardTapped)
		addSubview(skipForwardButton)

		// Title label
		titleLabel.font = .systemFont(ofSize: 11)
		titleLabel.textColor = .secondaryLabelColor
		titleLabel.lineBreakMode = .byTruncatingTail
		titleLabel.maximumNumberOfLines = 1
		titleLabel.isHidden = true
		addSubview(titleLabel)

		setupConstraints()
	}

	private func setupConstraints() {
		skipBackwardButton.translatesAutoresizingMaskIntoConstraints = false
		playPauseButton.translatesAutoresizingMaskIntoConstraints = false
		skipForwardButton.translatesAutoresizingMaskIntoConstraints = false
		titleLabel.translatesAutoresizingMaskIntoConstraints = false

		NSLayoutConstraint.activate([
			// Play/pause button (center)
			playPauseButton.centerXAnchor.constraint(equalTo: centerXAnchor),
			playPauseButton.centerYAnchor.constraint(equalTo: centerYAnchor),
			playPauseButton.widthAnchor.constraint(equalToConstant: 28),
			playPauseButton.heightAnchor.constraint(equalToConstant: 28),

			// Skip backward button
			skipBackwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipBackwardButton.trailingAnchor.constraint(equalTo: playPauseButton.leadingAnchor, constant: -8),
			skipBackwardButton.widthAnchor.constraint(equalToConstant: 24),
			skipBackwardButton.heightAnchor.constraint(equalToConstant: 24),

			// Skip forward button
			skipForwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipForwardButton.leadingAnchor.constraint(equalTo: playPauseButton.trailingAnchor, constant: 8),
			skipForwardButton.widthAnchor.constraint(equalToConstant: 24),
			skipForwardButton.heightAnchor.constraint(equalToConstant: 24),

			// Title label (to the right of skip forward)
			titleLabel.leadingAnchor.constraint(equalTo: skipForwardButton.trailingAnchor, constant: 12),
			titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
			titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -8),
			titleLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 200),
		])
	}

	private func updatePlayPauseButton() {
		let symbolName = isPlaying ? "pause.fill" : "play.fill"
		playPauseButton.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: isPlaying ? "Pause" : "Play")
	}

	func updateState() {
		let manager = TextToSpeechManager.shared
		isPlaying = (manager.playbackState == .playing)
		articleTitle = manager.currentQueueItem?.title

		// Enable/disable buttons based on queue state
		skipBackwardButton.isEnabled = manager.hasPrevious
		skipForwardButton.isEnabled = manager.hasNext
		playPauseButton.isEnabled = manager.queueCount > 0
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
}
