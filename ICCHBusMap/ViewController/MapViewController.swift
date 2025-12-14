import UIKit
import MapLibre

class MapViewController: UIViewController {
  
  private var mapView: MLNMapView!
  private var currentAnnotations: [BusStopAnnotation] = []
  private var selectedAnnotation: BusStopAnnotation?
  private var isShowingSelectedBusStop = false
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    // 広島駅の座標
    let hiroshimaStation = CLLocationCoordinate2D(latitude: 34.397778, longitude: 132.475278)
    
    // MapLibreのMapViewを作成
    mapView = MLNMapView(frame: view.bounds, styleURL: URL(string: "https://tile.openstreetmap.jp/styles/osm-bright-ja/style.json"))
    
    // マップの中心とズームレベルを設定
    mapView.setCenter(hiroshimaStation, zoomLevel: 16, animated: false)
    
    // AutoLayoutの設定
    mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    
    // デリゲートを設定
    mapView.delegate = self
    
    // 現在地の表示を有効化
    mapView.showsUserLocation = true
    
    view.addSubview(mapView)
  }
  
  // MARK: - Public Methods
  
  func updateBusStopAnnotations(_ busStops: [BusStop]) {
    // 選択表示中は更新しない
    guard !isShowingSelectedBusStop else { return }
    
    // 既存のアノテーションを削除
    if !currentAnnotations.isEmpty {
      mapView.removeAnnotations(currentAnnotations)
    }
    if let selected = selectedAnnotation {
      mapView.removeAnnotation(selected)
      selectedAnnotation = nil
    }
    
    // 新しいアノテーションを作成
    currentAnnotations = busStops.map { BusStopAnnotation(busStop: $0) }
    
    // アノテーションを追加
    mapView.addAnnotations(currentAnnotations)
    
    // 一番近いバス停（最初のバス停）に地図の中心を移動
    if let nearestBusStop = busStops.first {
      mapView.setCenter(nearestBusStop.coordinate, zoomLevel: 16, animated: true)
    }
  }
  
  func showSelectedBusStop(_ busStop: BusStop) {
    isShowingSelectedBusStop = true
    
    // 既存のアノテーションを削除
    if !currentAnnotations.isEmpty {
      mapView.removeAnnotations(currentAnnotations)
    }
    
    // 選択されたバス停のアノテーションを作成
    selectedAnnotation = BusStopAnnotation(busStop: busStop)
    if let annotation = selectedAnnotation {
      mapView.addAnnotation(annotation)
    }
    
    // 選択されたバス停に地図の中心を移動
    mapView.setCenter(busStop.coordinate, zoomLevel: 17, animated: true)
  }
  
  func restoreNearestBusStops() {
    isShowingSelectedBusStop = false
    
    // 選択されたアノテーションを削除
    if let selected = selectedAnnotation {
      mapView.removeAnnotation(selected)
      selectedAnnotation = nil
    }
    
    // 元のアノテーションを再表示
    if !currentAnnotations.isEmpty {
      mapView.addAnnotations(currentAnnotations)
      
      // 一番近いバス停に地図の中心を移動
      if let nearestAnnotation = currentAnnotations.first {
        mapView.setCenter(nearestAnnotation.busStop.coordinate, zoomLevel: 16, animated: true)
      }
    }
  }
}

// MARK: - MLNMapViewDelegate

extension MapViewController: MLNMapViewDelegate {
  
  func mapView(_ mapView: MLNMapView, viewFor annotation: MLNAnnotation) -> MLNAnnotationView? {
    guard let busStopAnnotation = annotation as? BusStopAnnotation else {
      return nil
    }
    
    // 選択されたバス停の場合は専用のビューを使用
    if isShowingSelectedBusStop && selectedAnnotation === busStopAnnotation {
      let reuseIdentifier = SelectedBusStopAnnotationView.reuseIdentifier
      
      var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: reuseIdentifier) as? SelectedBusStopAnnotationView
      
      if annotationView == nil {
        annotationView = SelectedBusStopAnnotationView(reuseIdentifier: reuseIdentifier)
      }
      
      annotationView?.configure(with: busStopAnnotation)
      return annotationView
    }
    
    // 通常のバス停リスト表示
    let reuseIdentifier = BusStopAnnotationView.reuseIdentifier
    
    var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: reuseIdentifier) as? BusStopAnnotationView
    
    if annotationView == nil {
      annotationView = BusStopAnnotationView(reuseIdentifier: reuseIdentifier)
    }
    
    // アノテーションのランク（順番）を取得
    if let rank = currentAnnotations.firstIndex(where: { $0 === busStopAnnotation }) {
      annotationView?.configure(with: busStopAnnotation, rank: rank + 1)
    }
    
    return annotationView
  }
  
  func mapView(_ mapView: MLNMapView, didSelect annotation: MLNAnnotation) {
    guard let busStopAnnotation = annotation as? BusStopAnnotation else {
      return
    }
    
    let busStop = busStopAnnotation.busStop
    let platformInfo = busStop.platformCode != nil ? " (のりば: \(busStop.platformCode!))" : ""
    print("マップ上のバス停を選択しました: \(busStop.stopName)\(platformInfo)")
  }
}
