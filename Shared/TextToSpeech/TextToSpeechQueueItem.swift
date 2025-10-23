//
//  TextToSpeechQueueItem.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import Foundation

/// Represents a single article in the text-to-speech reading queue
struct TextToSpeechQueueItem: Codable, Identifiable, Equatable {

	let id: String
	let articleID: String
	let accountID: String
	let title: String?
	let dateAdded: Date

	init(articleID: String, accountID: String, title: String?) {
		self.id = UUID().uuidString
		self.articleID = articleID
		self.accountID = accountID
		self.title = title
		self.dateAdded = Date()
	}

	static func == (lhs: TextToSpeechQueueItem, rhs: TextToSpeechQueueItem) -> Bool {
		return lhs.id == rhs.id
	}
}
