//
//  TextToSpeechMiniPlayerWindowController.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import AppKit

final class TextToSpeechMiniPlayerWindowController: NSWindowController {

	static let shared = TextToSpeechMiniPlayerWindowController()

	private let miniPlayerView = TextToSpeechMiniPlayerView(frame: NSRect(x: 0, y: 0, width: 320, height: 120))

	private init() {
		let panel = NSPanel(
			contentRect: NSRect(x: 0, y: 0, width: 320, height: 120),
			styleMask: [.nonactivatingPanel, .utilityWindow],
			backing: .buffered,
			defer: false
		)

		super.init(window: panel)

		panel.isFloatingPanel = true
		panel.level = .floating
		panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
		panel.isMovableByWindowBackground = true
		panel.backgroundColor = .clear
		panel.hasShadow = true
		panel.titleVisibility = .hidden
		panel.titlebarAppearsTransparent = true

		miniPlayerView.delegate = self
		panel.contentView = miniPlayerView

		setupObservers()
		positionWindow()
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	deinit {
		NotificationCenter.default.removeObserver(self)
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

	func show() {
		guard let window = window else { return }
		positionWindow()
		updateUI()
		window.orderFront(nil)
	}

	func hide() {
		window?.orderOut(nil)
	}

	private func positionWindow() {
		guard let window = window, let screen = NSScreen.main else { return }

		let screenFrame = screen.visibleFrame
		let windowSize = window.frame.size
		let xPos = screenFrame.maxX - windowSize.width - 20
		let yPos = screenFrame.minY + 20

		window.setFrameOrigin(NSPoint(x: xPos, y: yPos))
	}

	private func updateUI() {
		let manager = TextToSpeechManager.shared

		// Update play/pause state
		miniPlayerView.isPlaying = (manager.playbackState == .playing)

		// Update article title
		if let currentItem = manager.currentQueueItem {
			miniPlayerView.articleTitle = currentItem.title ?? "Untitled Article"
		} else {
			miniPlayerView.articleTitle = "No article"
		}

		// Update queue info
		let queueCount = manager.queueCount
		if queueCount > 0 {
			miniPlayerView.queueInfo = "\(queueCount) article\(queueCount == 1 ? "" : "s") in queue"
		} else {
			miniPlayerView.queueInfo = "Queue empty"
		}
	}

	@objc private func playbackStateDidChange() {
		updateUI()

		// Show mini player when playback starts, hide when stopped
		let manager = TextToSpeechManager.shared
		if manager.playbackState == .stopped && manager.queueCount == 0 {
			hide()
		} else if manager.playbackState != .stopped {
			show()
		}
	}

	@objc private func queueDidChange() {
		updateUI()

		// Show mini player when items are added to queue
		if TextToSpeechManager.shared.queueCount > 0 {
			show()
		}
	}

	@objc private func didStartArticle() {
		updateUI()
	}
}

extension TextToSpeechMiniPlayerWindowController: TextToSpeechMiniPlayerViewDelegate {

	func miniPlayerDidTapPlayPause() {
		TextToSpeechManager.shared.togglePlayPause()
	}

	func miniPlayerDidTapSkipForward() {
		TextToSpeechManager.shared.skipToNext()
	}

	func miniPlayerDidTapSkipBackward() {
		TextToSpeechManager.shared.skipToPrevious()
	}

	func miniPlayerDidTapClose() {
		TextToSpeechManager.shared.clearQueue()
		hide()
	}
}
