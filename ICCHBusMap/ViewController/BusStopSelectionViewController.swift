//
//  BusStopSelectionViewController.swift
//  ICCHBusMap
//
//  Created by 井上晴稀 on 2025/12/14.
//

import UIKit

protocol BusStopSelectionDelegate: AnyObject {
    func busStopSelectionViewController(_ viewController: BusStopSelectionViewController, didSelectBusStop busStop: BusStop)
}

class BusStopSelectionViewController: UIViewController {

    // MARK: - Properties

    weak var delegate: BusStopSelectionDelegate?

    private var nearestBusStops: [BusStop] = [] {
        didSet {
            tableView.reloadData()
            updateLoadingState()
        }
    }
  
  // MARK: - UI Components
  
  private lazy var titleLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.text = "バス停を選択"
    label.font = .systemFont(ofSize: 20, weight: .bold)
    label.textColor = .label
    return label
  }()
  
  private lazy var tableView: UITableView = {
    let tableView = UITableView(frame: .zero, style: .plain)
    tableView.translatesAutoresizingMaskIntoConstraints = false
    tableView.delegate = self
    tableView.dataSource = self
    tableView.register(BusStopCell.self, forCellReuseIdentifier: BusStopCell.reuseIdentifier)
    tableView.rowHeight = 60
    tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
    return tableView
  }()
  
  private lazy var loadingIndicator: UIActivityIndicatorView = {
    let indicator = UIActivityIndicatorView(style: .medium)
    indicator.translatesAutoresizingMaskIntoConstraints = false
    indicator.hidesWhenStopped = true
    return indicator
  }()
  
  private lazy var loadingLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.text = "最寄りのバス停を検索中..."
    label.textColor = .secondaryLabel
    label.font = .systemFont(ofSize: 14)
    label.textAlignment = .center
    return label
  }()
  
  private lazy var loadingStackView: UIStackView = {
    let stackView = UIStackView(arrangedSubviews: [loadingIndicator, loadingLabel])
    stackView.translatesAutoresizingMaskIntoConstraints = false
    stackView.axis = .vertical
    stackView.spacing = 8
    stackView.alignment = .center
    return stackView
  }()
  
  // MARK: - Lifecycle
  
  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    updateLoadingState()
  }
  
  // MARK: - Setup
  
  private func setupUI() {
    view.backgroundColor = .systemBackground
    
    view.addSubview(titleLabel)
    view.addSubview(tableView)
    view.addSubview(loadingStackView)
    
    NSLayoutConstraint.activate([
      titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
      titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
      titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
      
      tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
      tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      
      loadingStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      loadingStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
    ])
  }
  
  private func updateLoadingState() {
    let isLoading = nearestBusStops.isEmpty
    
    tableView.isHidden = isLoading
    loadingStackView.isHidden = !isLoading
    
    if isLoading {
      loadingIndicator.startAnimating()
    } else {
      loadingIndicator.stopAnimating()
    }
  }
  
  // MARK: - Public Methods
  
  func updateNearestBusStops(_ busStops: [BusStop]) {
    nearestBusStops = busStops
  }
}

// MARK: - UITableViewDataSource

extension BusStopSelectionViewController: UITableViewDataSource {
  
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return nearestBusStops.count
  }
  
  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    guard let cell = tableView.dequeueReusableCell(withIdentifier: BusStopCell.reuseIdentifier, for: indexPath) as? BusStopCell else {
      return UITableViewCell()
    }
    
    let busStop = nearestBusStops[indexPath.row]
    let rank = indexPath.row + 1
    cell.configure(with: busStop, rank: rank)
    
    return cell
  }
}

// MARK: - UITableViewDelegate

extension BusStopSelectionViewController: UITableViewDelegate {
  
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let busStop = nearestBusStops[indexPath.row]
        delegate?.busStopSelectionViewController(self, didSelectBusStop: busStop)
    }
}

// MARK: - BusStopCell

class BusStopCell: UITableViewCell {
  
  static let reuseIdentifier = "BusStopCell"
  
  private let circleSize: CGFloat = 32
  
  private lazy var circleView: UIView = {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    view.backgroundColor = .systemBlue
    view.layer.cornerRadius = circleSize / 2
    view.layer.borderColor = UIColor.white.cgColor
    view.layer.borderWidth = 2
    return view
  }()
  
  private lazy var numberLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.font = .systemFont(ofSize: 16, weight: .bold)
    label.textColor = .white
    label.textAlignment = .center
    return label
  }()
  
  private lazy var busStopNameLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.font = .systemFont(ofSize: 17, weight: .medium)
    label.textColor = .label
    return label
  }()
  
  private lazy var platformLabel: UILabel = {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.font = .systemFont(ofSize: 14)
    label.textColor = .secondaryLabel
    return label
  }()
  
  private lazy var textStackView: UIStackView = {
    let stackView = UIStackView(arrangedSubviews: [busStopNameLabel, platformLabel])
    stackView.translatesAutoresizingMaskIntoConstraints = false
    stackView.axis = .vertical
    stackView.spacing = 4
    stackView.alignment = .leading
    return stackView
  }()
  
  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    setupCell()
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  private func setupCell() {
    contentView.addSubview(circleView)
    circleView.addSubview(numberLabel)
    contentView.addSubview(textStackView)
    accessoryType = .disclosureIndicator
    
    NSLayoutConstraint.activate([
      circleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
      circleView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      circleView.widthAnchor.constraint(equalToConstant: circleSize),
      circleView.heightAnchor.constraint(equalToConstant: circleSize),
      
      numberLabel.centerXAnchor.constraint(equalTo: circleView.centerXAnchor),
      numberLabel.centerYAnchor.constraint(equalTo: circleView.centerYAnchor),
      
      textStackView.leadingAnchor.constraint(equalTo: circleView.trailingAnchor, constant: 12),
      textStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
      textStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
    ])
  }
  
  func configure(with busStop: BusStop, rank: Int) {
    numberLabel.text = "\(rank)"
    busStopNameLabel.text = busStop.stopName
    
    if let platformCode = busStop.platformCode {
      platformLabel.text = "のりば: \(platformCode)"
      platformLabel.isHidden = false
    } else {
      platformLabel.isHidden = true
    }
  }
}
