import Foundation
import CoreLocation

class LocationManager: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var locationCallback: ((CLLocation) -> Void)?
  
  init(onLocationUpdate: @escaping (CLLocation) -> Void) {
    self.locationCallback = onLocationUpdate
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
  }
  
  func requestLocation() {
    let status = manager.authorizationStatus
    
    switch status {
    case .notDetermined:
      manager.requestWhenInUseAuthorization()
    case .authorizedWhenInUse, .authorizedAlways:
      manager.requestLocation()
    case .denied, .restricted:
      print("位置情報の利用が許可されていません")
    @unknown default:
      print("不明な位置情報の状態")
    }
  }
  
  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    let status = manager.authorizationStatus
    
    if status == .authorizedWhenInUse || status == .authorizedAlways {
      manager.requestLocation()
    }
  }
  
  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.first else { return }
    locationCallback?(location)
  }
  
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    print("位置情報の取得に失敗しました: \(error.localizedDescription)")
  }
}
