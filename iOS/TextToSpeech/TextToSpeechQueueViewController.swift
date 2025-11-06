//
//  TextToSpeechQueueViewController.swift
//  NetNewsWire
//
//  Created by Claude Code on 10/23/25.
//

import UIKit

final class TextToSpeechQueueViewController: UIViewController {

	private let tableView = UITableView()
	private let emptyLabel = UILabel()

	override func viewDidLoad() {
		super.viewDidLoad()

		title = "Reading Queue"
		view.backgroundColor = .systemBackground

		setupTableView()
		setupEmptyLabel()
		setupObservers()
		reloadData()
	}

	deinit {
		NotificationCenter.default.removeObserver(self)
	}

	private func setupTableView() {
		tableView.delegate = self
		tableView.dataSource = self
		tableView.register(UITableViewCell.self, forCellReuseIdentifier: "QueueCell")
		tableView.translatesAutoresizingMaskIntoConstraints = false
		view.addSubview(tableView)

		NSLayoutConstraint.activate([
			tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
			tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
			tableView.topAnchor.constraint(equalTo: view.topAnchor),
			tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
		])
	}

	private func setupEmptyLabel() {
		emptyLabel.text = "No articles in queue"
		emptyLabel.textAlignment = .center
		emptyLabel.textColor = .secondaryLabel
		emptyLabel.font = .systemFont(ofSize: 16)
		emptyLabel.isHidden = true
		emptyLabel.translatesAutoresizingMaskIntoConstraints = false
		view.addSubview(emptyLabel)

		NSLayoutConstraint.activate([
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
		reloadData()
	}
}

extension TextToSpeechQueueViewController: UITableViewDataSource {

	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return TextToSpeechManager.shared.queueCount
	}

	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = tableView.dequeueReusableCell(withIdentifier: "QueueCell", for: indexPath)

		guard let items = TextToSpeechManager.shared.getQueueItems(),
			  indexPath.row < items.count else {
			return cell
		}

		let item = items[indexPath.row]
		cell.textLabel?.text = item.title ?? "Untitled Article"

		// Highlight current playing article
		if let currentItem = TextToSpeechManager.shared.currentQueueItem,
		   item.id == currentItem.id {
			cell.textLabel?.textColor = .systemBlue
			cell.textLabel?.font = .boldSystemFont(ofSize: 17)
		} else {
			cell.textLabel?.textColor = .label
			cell.textLabel?.font = .systemFont(ofSize: 17)
		}

		return cell
	}
}

extension TextToSpeechQueueViewController: UITableViewDelegate {

	func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		guard let items = TextToSpeechManager.shared.getQueueItems(),
			  indexPath.row < items.count else {
			return nil
		}

		let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
			TextToSpeechManager.shared.removeFromQueue(itemID: items[indexPath.row].id)
			completion(true)
		}

		return UISwipeActionsConfiguration(actions: [deleteAction])
	}
}
