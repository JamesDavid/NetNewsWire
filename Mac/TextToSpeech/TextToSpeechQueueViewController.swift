//
//  TextToSpeechQueueViewController.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import AppKit

final class TextToSpeechQueueViewController: NSViewController {

	private let scrollView = NSScrollView()
	private let tableView = NSTableView()
	private let emptyLabel = NSTextField(labelWithString: "No articles in queue")

	override func loadView() {
		view = NSView()
	}

	override func viewDidLoad() {
		super.viewDidLoad()

		setupTableView()
		setupObservers()
		reloadData()
	}

	deinit {
		NotificationCenter.default.removeObserver(self)
	}

	private func setupTableView() {
		// Configure table view
		tableView.style = .plain
		tableView.rowSizeStyle = .default
		tableView.usesAlternatingRowBackgroundColors = false
		tableView.allowsMultipleSelection = false
		tableView.delegate = self
		tableView.dataSource = self

		// Add column
		let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("title"))
		column.title = "Reading Queue"
		column.minWidth = 200
		tableView.addTableColumn(column)

		// Configure scroll view
		scrollView.documentView = tableView
		scrollView.hasVerticalScroller = true
		scrollView.hasHorizontalScroller = false
		scrollView.autohidesScrollers = true
		scrollView.translatesAutoresizingMaskIntoConstraints = false
		view.addSubview(scrollView)

		// Empty state label
		emptyLabel.translatesAutoresizingMaskIntoConstraints = false
		emptyLabel.alignment = .center
		emptyLabel.textColor = .secondaryLabelColor
		emptyLabel.font = .systemFont(ofSize: 14)
		emptyLabel.isHidden = true
		view.addSubview(emptyLabel)

		NSLayoutConstraint.activate([
			scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
			scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
			scrollView.topAnchor.constraint(equalTo: view.topAnchor),
			scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

			emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
			emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
		])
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
			selector: #selector(didStartArticle),
			name: .TextToSpeechDidStartArticle,
			object: nil
		)
	}

	private func reloadData() {
		tableView.reloadData()
		emptyLabel.isHidden = TextToSpeechManager.shared.queueCount > 0
	}

	@objc private func queueDidChange() {
		reloadData()
	}

	@objc private func didStartArticle() {
		// Highlight current article
		if let currentItem = TextToSpeechManager.shared.currentQueueItem,
		   let items = TextToSpeechManager.shared.getQueueItems(),
		   let index = items.firstIndex(where: { $0.id == currentItem.id }) {
			tableView.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)
			tableView.scrollRowToVisible(index)
		}
	}
}

extension TextToSpeechQueueViewController: NSTableViewDataSource {

	func numberOfRows(in tableView: NSTableView) -> Int {
		return TextToSpeechManager.shared.queueCount
	}

	func tableView(_ tableView: NSTableView, objectValueFor tableColumn: NSTableColumn?, row: Int) -> Any? {
		guard let items = TextToSpeechManager.shared.getQueueItems(),
			  row < items.count else {
			return nil
		}
		return items[row].title ?? "Untitled Article"
	}
}

extension TextToSpeechQueueViewController: NSTableViewDelegate {

	func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
		let identifier = NSUserInterfaceItemIdentifier("QueueCell")
		var cell = tableView.makeView(withIdentifier: identifier, owner: self) as? NSTableCellView

		if cell == nil {
			cell = NSTableCellView()
			cell?.identifier = identifier

			let textField = NSTextField(labelWithString: "")
			textField.lineBreakMode = .byTruncatingTail
			textField.translatesAutoresizingMaskIntoConstraints = false
			cell?.addSubview(textField)
			cell?.textField = textField

			NSLayoutConstraint.activate([
				textField.leadingAnchor.constraint(equalTo: cell!.leadingAnchor, constant: 8),
				textField.trailingAnchor.constraint(equalTo: cell!.trailingAnchor, constant: -8),
				textField.centerYAnchor.constraint(equalTo: cell!.centerYAnchor),
			])
		}

		guard let items = TextToSpeechManager.shared.getQueueItems(),
			  row < items.count else {
			return cell
		}

		cell?.textField?.stringValue = items[row].title ?? "Untitled Article"

		// Highlight current playing article
		if let currentItem = TextToSpeechManager.shared.currentQueueItem,
		   items[row].id == currentItem.id {
			cell?.textField?.textColor = .systemBlue
			cell?.textField?.font = .boldSystemFont(ofSize: NSFont.systemFontSize)
		} else {
			cell?.textField?.textColor = .labelColor
			cell?.textField?.font = .systemFont(ofSize: NSFont.systemFontSize)
		}

		return cell
	}

	func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool {
		return true
	}

	func tableView(_ tableView: NSTableView, rowActionsForRow row: Int, edge: NSTableView.RowActionEdge) -> [NSTableViewRowAction] {
		if edge == .trailing {
			let deleteAction = NSTableViewRowAction(style: .destructive, title: "Delete") { [weak self] _, row in
				guard let items = TextToSpeechManager.shared.getQueueItems(),
					  row < items.count else {
					return
				}
				TextToSpeechManager.shared.removeFromQueue(itemID: items[row].id)
			}
			return [deleteAction]
		}
		return []
	}
}
