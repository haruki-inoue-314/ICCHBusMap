//
//  ViewController.swift
//  ICCHBusMap
//
//  Created by 井上晴稀 on 2025/12/14.
//

import UIKit

class MainViewController: UIViewController {
  
  private let mapViewController = MapViewController()
  private let busStopService = BusStopService()
  private let stopTimeService = StopTimeService()
  private let busStopSelectionViewController = BusStopSelectionViewController()
  
  private lazy var locationManager: LocationManager = {
    LocationManager { [weak self] location in
      guard let self = self else { return }
      let nearestBusStops = self.busStopService.findNearestBusStops(from: location, limit: 3)
      DispatchQueue.main.async {
        // シートのバス停リストを更新
        self.busStopSelectionViewController.updateNearestBusStops(nearestBusStops)
        // マップのアノテーションを更新
        self.mapViewController.updateBusStopAnnotations(nearestBusStops)
      }
    }
  }()
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    // デリゲートを設定
    busStopSelectionViewController.delegate = self
    
    // MapViewControllerを子ViewControllerとして追加
    addChild(mapViewController)
    view.addSubview(mapViewController.view)
    mapViewController.view.frame = view.bounds
    mapViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    mapViewController.didMove(toParent: self)
    
    // 現在地を取得して最寄りのバス停を表示
    locationManager.requestLocation()
  }
  
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    
    // バス停選択シートを表示
    presentBusStopSelectionSheet()
  }
  
  private func presentBusStopSelectionSheet() {
    // シートの設定
    if let sheet = busStopSelectionViewController.sheetPresentationController {
      // 小・中・フルサイズのdetentsを設定
      sheet.detents = [
        .custom(identifier: .init("small")) { context in
          return 80
        },
        .custom(identifier: .init("middle")) { context in
          return 280
        },
        .large()
      ]
      
      // デフォルトは中サイズ
      sheet.selectedDetentIdentifier = .init("middle")
      
      // シートの下に表示されているコンテンツ（マップ）を操作可能にする
      sheet.largestUndimmedDetentIdentifier = .large
      
      // グラバー（上部のバー）を表示
      sheet.prefersGrabberVisible = true
      
      // スクロール時にシートを拡大する
      sheet.prefersScrollingExpandsWhenScrolledToEdge = true
      
      // 角丸の設定
      sheet.preferredCornerRadius = 16
    }
    
    // シートを閉じることができないように設定
    busStopSelectionViewController.isModalInPresentation = true
    
    present(busStopSelectionViewController, animated: true)
  }
  
  private func presentBusScheduleSheet(for busStop: BusStop) {
    let scheduleVC = BusScheduleViewController(busStop: busStop, stopTimeService: stopTimeService)
    scheduleVC.delegate = self
    
    // シートの設定
    if let sheet = scheduleVC.sheetPresentationController {
      sheet.detents = [
        .custom(identifier: .init("schedule")) { context in
          return 320
        },
        .large()
      ]
      
      sheet.selectedDetentIdentifier = .init("schedule")
      sheet.largestUndimmedDetentIdentifier = .large
      sheet.prefersGrabberVisible = true
      sheet.preferredCornerRadius = 16
    }
    
    // マップ上のアノテーションを選択されたバス停のみに変更
    mapViewController.showSelectedBusStop(busStop)
    
    // バス停選択シートの上に時刻表シートを表示
    busStopSelectionViewController.present(scheduleVC, animated: true)
  }
}

// MARK: - BusStopSelectionDelegate

extension MainViewController: BusStopSelectionDelegate {
  
  func busStopSelectionViewController(_ viewController: BusStopSelectionViewController, didSelectBusStop busStop: BusStop) {
    presentBusScheduleSheet(for: busStop)
  }
}

// MARK: - BusScheduleViewControllerDelegate

extension MainViewController: BusScheduleViewControllerDelegate {
  
  func busScheduleViewControllerDidDismiss(_ viewController: BusScheduleViewController) {
    // マップのアノテーションを元に戻す
    mapViewController.restoreNearestBusStops()
  }
}

