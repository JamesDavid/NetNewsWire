//
//  TextToSpeechMiniPlayerView.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import AppKit

protocol TextToSpeechMiniPlayerViewDelegate: AnyObject {
	func miniPlayerDidTapPlayPause()
	func miniPlayerDidTapSkipForward()
	func miniPlayerDidTapSkipBackward()
	func miniPlayerDidTapClose()
}

final class TextToSpeechMiniPlayerView: NSView {

	weak var delegate: TextToSpeechMiniPlayerViewDelegate?

	private let playPauseButton = NSButton()
	private let skipForwardButton = NSButton()
	private let skipBackwardButton = NSButton()
	private let closeButton = NSButton()
	private let titleLabel = NSTextField(labelWithString: "")
	private let queueLabel = NSTextField(labelWithString: "")

	var isPlaying: Bool = false {
		didSet {
			updatePlayPauseButton()
		}
	}

	var articleTitle: String? {
		didSet {
			titleLabel.stringValue = articleTitle ?? "No article"
		}
	}

	var queueInfo: String? {
		didSet {
			queueLabel.stringValue = queueInfo ?? ""
		}
	}

	override init(frame: NSRect) {
		super.init(frame: frame)
		setupView()
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		setupView()
	}

	private func setupView() {
		wantsLayer = true
		layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
		layer?.cornerRadius = 8.0

		// Shadow
		shadow = NSShadow()
		shadow?.shadowColor = NSColor.black.withAlphaComponent(0.3)
		shadow?.shadowOffset = NSSize(width: 0, height: -2)
		shadow?.shadowBlurRadius = 8

		setupControls()
		setupConstraints()
	}

	private func setupControls() {
		// Close button
		closeButton.image = NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: "Close")
		closeButton.isBordered = false
		closeButton.bezelStyle = .texturedSquare
		closeButton.target = self
		closeButton.action = #selector(closeTapped)
		addSubview(closeButton)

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
		titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .medium)
		titleLabel.textColor = NSColor.labelColor
		titleLabel.lineBreakMode = .byTruncatingTail
		titleLabel.maximumNumberOfLines = 1
		addSubview(titleLabel)

		// Queue label
		queueLabel.font = NSFont.systemFont(ofSize: 10)
		queueLabel.textColor = NSColor.secondaryLabelColor
		queueLabel.maximumNumberOfLines = 1
		addSubview(queueLabel)
	}

	private func setupConstraints() {
		closeButton.translatesAutoresizingMaskIntoConstraints = false
		skipBackwardButton.translatesAutoresizingMaskIntoConstraints = false
		playPauseButton.translatesAutoresizingMaskIntoConstraints = false
		skipForwardButton.translatesAutoresizingMaskIntoConstraints = false
		titleLabel.translatesAutoresizingMaskIntoConstraints = false
		queueLabel.translatesAutoresizingMaskIntoConstraints = false

		NSLayoutConstraint.activate([
			// Close button (top right)
			closeButton.topAnchor.constraint(equalTo: topAnchor, constant: 8),
			closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
			closeButton.widthAnchor.constraint(equalToConstant: 20),
			closeButton.heightAnchor.constraint(equalToConstant: 20),

			// Title label
			titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
			titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
			titleLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),

			// Queue label
			queueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
			queueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
			queueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),

			// Control buttons (centered horizontally)
			playPauseButton.topAnchor.constraint(equalTo: queueLabel.bottomAnchor, constant: 12),
			playPauseButton.centerXAnchor.constraint(equalTo: centerXAnchor),
			playPauseButton.widthAnchor.constraint(equalToConstant: 32),
			playPauseButton.heightAnchor.constraint(equalToConstant: 32),
			playPauseButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),

			skipBackwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipBackwardButton.trailingAnchor.constraint(equalTo: playPauseButton.leadingAnchor, constant: -16),
			skipBackwardButton.widthAnchor.constraint(equalToConstant: 28),
			skipBackwardButton.heightAnchor.constraint(equalToConstant: 28),

			skipForwardButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
			skipForwardButton.leadingAnchor.constraint(equalTo: playPauseButton.trailingAnchor, constant: 16),
			skipForwardButton.widthAnchor.constraint(equalToConstant: 28),
			skipForwardButton.heightAnchor.constraint(equalToConstant: 28),
		])
	}

	private func updatePlayPauseButton() {
		let symbolName = isPlaying ? "pause.fill" : "play.fill"
		playPauseButton.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: isPlaying ? "Pause" : "Play")
	}

	@objc private func playPauseTapped() {
		delegate?.miniPlayerDidTapPlayPause()
	}

	@objc private func skipForwardTapped() {
		delegate?.miniPlayerDidTapSkipForward()
	}

	@objc private func skipBackwardTapped() {
		delegate?.miniPlayerDidTapSkipBackward()
	}

	@objc private func closeTapped() {
		delegate?.miniPlayerDidTapClose()
	}
}
