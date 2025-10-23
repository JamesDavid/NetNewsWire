//
//  TextToSpeechQueue.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import Foundation

/// Manages the FIFO queue of articles to be read aloud
final class TextToSpeechQueue: Codable {

	private(set) var items: [TextToSpeechQueueItem] = []
	private(set) var currentIndex: Int = 0

	var currentItem: TextToSpeechQueueItem? {
		guard currentIndex >= 0 && currentIndex < items.count else { return nil }
		return items[currentIndex]
	}

	var hasNext: Bool {
		return currentIndex < items.count - 1
	}

	var hasPrevious: Bool {
		return currentIndex > 0
	}

	var isEmpty: Bool {
		return items.isEmpty
	}

	var count: Int {
		return items.count
	}

	init() {}

	/// Add an article to the end of the queue
	func addItem(_ item: TextToSpeechQueueItem) {
		items.append(item)
	}

	/// Remove a specific item from the queue
	func removeItem(withID id: String) {
		if let index = items.firstIndex(where: { $0.id == id }) {
			items.remove(at: index)
			// Adjust current index if needed
			if currentIndex >= items.count {
				currentIndex = max(0, items.count - 1)
			}
		}
	}

	/// Move to the next item in the queue
	func moveToNext() -> TextToSpeechQueueItem? {
		guard hasNext else { return nil }
		currentIndex += 1
		return currentItem
	}

	/// Move to the previous item in the queue
	func moveToPrevious() -> TextToSpeechQueueItem? {
		guard hasPrevious else { return nil }
		currentIndex -= 1
		return currentItem
	}

	/// Reset to the beginning of the queue
	func reset() {
		currentIndex = 0
	}

	/// Clear all items from the queue
	func clear() {
		items.removeAll()
		currentIndex = 0
	}

	/// Check if an article is already in the queue
	func containsArticle(articleID: String) -> Bool {
		return items.contains(where: { $0.articleID == articleID })
	}

	/// Restore queue state (used for persistence)
	func restore(items: [TextToSpeechQueueItem], currentIndex: Int) {
		self.items = items
		self.currentIndex = max(0, min(currentIndex, items.count - 1))
	}
}
