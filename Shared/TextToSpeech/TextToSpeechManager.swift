//
//  TextToSpeechManager.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import Foundation
import AVFoundation
import Articles
import Account
import os.log

extension Notification.Name {
	static let TextToSpeechQueueDidChange = Notification.Name("TextToSpeechQueueDidChange")
	static let TextToSpeechPlaybackStateDidChange = Notification.Name("TextToSpeechPlaybackStateDidChange")
	static let TextToSpeechDidStartArticle = Notification.Name("TextToSpeechDidStartArticle")
	static let TextToSpeechDidFinishArticle = Notification.Name("TextToSpeechDidFinishArticle")
}

/// Manages text-to-speech playback of articles
final class TextToSpeechManager: NSObject {

	static let shared = TextToSpeechManager()

	enum PlaybackState {
		case stopped
		case playing
		case paused
	}

	private let synthesizer = AVSpeechSynthesizer()
	private let queue = TextToSpeechQueue()
	private var currentArticle: Article?

	private(set) var playbackState: PlaybackState = .stopped {
		didSet {
			if oldValue != playbackState {
				NotificationCenter.default.post(name: .TextToSpeechPlaybackStateDidChange, object: self)
			}
		}
	}

	var currentQueueItem: TextToSpeechQueueItem? {
		return queue.currentItem
	}

	var queueCount: Int {
		return queue.count
	}

	var hasNext: Bool {
		return queue.hasNext
	}

	var hasPrevious: Bool {
		return queue.hasPrevious
	}

	func getQueueItems() -> [TextToSpeechQueueItem]? {
		return queue.items.isEmpty ? nil : queue.items
	}

	override private init() {
		super.init()
		synthesizer.delegate = self
		loadQueue()
	}

	// MARK: - Queue Management

	/// Add an article to the reading queue
	func addToQueue(article: Article) {
		guard !queue.containsArticle(articleID: article.articleID) else {
			os_log(.info, "Article %@ already in TTS queue", article.articleID)
			return
		}

		let item = TextToSpeechQueueItem(
			articleID: article.articleID,
			accountID: article.accountID,
			title: article.title
		)
		queue.addItem(item)
		saveQueue()
		NotificationCenter.default.post(name: .TextToSpeechQueueDidChange, object: self)

		os_log(.info, "Added article %@ to TTS queue", article.articleID)
	}

	/// Remove an article from the queue
	func removeFromQueue(itemID: String) {
		queue.removeItem(withID: itemID)
		saveQueue()
		NotificationCenter.default.post(name: .TextToSpeechQueueDidChange, object: self)
	}

	/// Clear the entire queue
	func clearQueue() {
		synthesizer.stopSpeaking(at: .immediate)
		queue.clear()
		currentArticle = nil
		playbackState = .stopped
		saveQueue()
		NotificationCenter.default.post(name: .TextToSpeechQueueDidChange, object: self)
	}

	// MARK: - Playback Control

	/// Start or resume playback
	func play() {
		if playbackState == .paused {
			synthesizer.continueSpeaking()
			playbackState = .playing
		} else if playbackState == .stopped, let queueItem = queue.currentItem {
			startReadingCurrentItem()
		}
	}

	/// Pause playback
	func pause() {
		guard playbackState == .playing else { return }
		synthesizer.pauseSpeaking(at: .word)
		playbackState = .paused
	}

	/// Toggle between play and pause
	func togglePlayPause() {
		if playbackState == .playing {
			pause()
		} else {
			play()
		}
	}

	/// Skip to the next article in the queue
	func skipToNext() {
		synthesizer.stopSpeaking(at: .immediate)
		guard let nextItem = queue.moveToNext() else {
			playbackState = .stopped
			return
		}
		saveQueue()
		startReadingCurrentItem()
	}

	/// Go back to the previous article in the queue
	func skipToPrevious() {
		synthesizer.stopSpeaking(at: .immediate)
		guard let previousItem = queue.moveToPrevious() else {
			playbackState = .stopped
			return
		}
		saveQueue()
		startReadingCurrentItem()
	}

	// MARK: - Private Methods

	private func startReadingCurrentItem() {
		guard let queueItem = queue.currentItem else {
			playbackState = .stopped
			return
		}

		// Fetch the article from the account
		guard let article = fetchArticle(articleID: queueItem.articleID, accountID: queueItem.accountID) else {
			os_log(.error, "Could not fetch article %@ for TTS", queueItem.articleID)
			skipToNext()
			return
		}

		currentArticle = article
		NotificationCenter.default.post(name: .TextToSpeechDidStartArticle, object: self, userInfo: ["article": article])

		// Extract text content
		let textToSpeak = extractTextContent(from: article)

		guard !textToSpeak.isEmpty else {
			os_log(.info, "No text content to speak for article %@", article.articleID)
			skipToNext()
			return
		}

		// Create utterance
		let utterance = AVSpeechUtterance(string: textToSpeak)
		utterance.rate = AVSpeechUtteranceDefaultSpeechRate
		utterance.voice = AVSpeechSynthesisVoice(language: "en-US")

		playbackState = .playing
		synthesizer.speak(utterance)

		os_log(.info, "Started reading article: %@", article.title ?? article.articleID)
	}

	private func extractTextContent(from article: Article) -> String {
		// Prefer plain text content
		if let contentText = article.contentText, !contentText.isEmpty {
			let titlePrefix = article.title.map { "\($0). " } ?? ""
			return titlePrefix + contentText
		}

		// Fall back to HTML content (needs stripping)
		if let contentHTML = article.contentHTML, !contentHTML.isEmpty {
			let titlePrefix = article.title.map { "\($0). " } ?? ""
			return titlePrefix + stripHTML(contentHTML)
		}

		// Fall back to summary
		if let summary = article.summary, !summary.isEmpty {
			let titlePrefix = article.title.map { "\($0). " } ?? ""
			return titlePrefix + summary
		}

		return article.title ?? ""
	}

	private func stripHTML(_ html: String) -> String {
		// Simple HTML stripping - remove tags and decode entities
		var text = html
		text = text.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
		text = text.replacingOccurrences(of: "&nbsp;", with: " ")
		text = text.replacingOccurrences(of: "&amp;", with: "&")
		text = text.replacingOccurrences(of: "&lt;", with: "<")
		text = text.replacingOccurrences(of: "&gt;", with: ">")
		text = text.replacingOccurrences(of: "&quot;", with: "\"")
		text = text.replacingOccurrences(of: "&#39;", with: "'")
		text = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
		return text.trimmingCharacters(in: .whitespacesAndNewlines)
	}

	private func fetchArticle(articleID: String, accountID: String) -> Article? {
		// Access the AccountManager to get the article
		guard let account = AccountManager.shared.existingAccount(with: accountID) else {
			return nil
		}

		// Fetch article from account's database
		return try? account.fetchArticles(.articleIDs([articleID])).first
	}

	// MARK: - Persistence

	private var queueFileURL: URL {
		let appSupportDirectory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
		let netNewsWireDirectory = appSupportDirectory.appendingPathComponent("NetNewsWire", isDirectory: true)
		try? FileManager.default.createDirectory(at: netNewsWireDirectory, withIntermediateDirectories: true)
		return netNewsWireDirectory.appendingPathComponent("TTSQueue.json")
	}

	private func saveQueue() {
		do {
			let encoder = JSONEncoder()
			let data = try encoder.encode(queue)
			try data.write(to: queueFileURL)
		} catch {
			os_log(.error, "Failed to save TTS queue: %@", error.localizedDescription)
		}
	}

	private func loadQueue() {
		guard FileManager.default.fileExists(atPath: queueFileURL.path) else {
			return
		}

		do {
			let data = try Data(contentsOf: queueFileURL)
			let decoder = JSONDecoder()
			let loadedQueue = try decoder.decode(TextToSpeechQueue.self, from: data)
			// Restore loaded queue state
			queue.restore(items: loadedQueue.items, currentIndex: loadedQueue.currentIndex)
			os_log(.info, "Loaded TTS queue with %d items", queue.count)
		} catch {
			os_log(.error, "Failed to load TTS queue: %@", error.localizedDescription)
		}
	}
}

// MARK: - AVSpeechSynthesizerDelegate

extension TextToSpeechManager: AVSpeechSynthesizerDelegate {

	func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
		guard let article = currentArticle else { return }

		NotificationCenter.default.post(name: .TextToSpeechDidFinishArticle, object: self, userInfo: ["article": article])

		// Move to next article automatically
		if queue.hasNext {
			skipToNext()
		} else {
			// End of queue
			playbackState = .stopped
			currentArticle = nil
		}
	}

	func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
		// Playback was cancelled, state already handled by the calling method
	}
}
