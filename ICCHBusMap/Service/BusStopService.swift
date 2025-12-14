import Foundation
import CoreLocation

class BusStopService {
  private var busStops: [BusStop] = []
  
  init() {
    loadBusStops()
  }
  
  private func loadBusStops() {
    guard let url = Bundle.main.url(forResource: "stops", withExtension: "geojson", subdirectory: "GeoJSON") else {
      print("GeoJSONファイルが見つかりません")
      return
    }
    
    do {
      let data = try Data(contentsOf: url)
      let decoder = JSONDecoder()
      let collection = try decoder.decode(BusStopCollection.self, from: data)
      busStops = collection.features
      print("バス停データを読み込みました: \(busStops.count)件")
    } catch {
      print("GeoJSONの読み込みに失敗しました: \(error)")
    }
  }
  
  func findNearestBusStops(from location: CLLocation, limit: Int = 3) -> [BusStop] {
    let sortedStops = busStops.sorted { stop1, stop2 in
      stop1.distance(from: location) < stop2.distance(from: location)
    }
    
    return Array(sortedStops.prefix(limit))
  }
  
  func printNearestBusStops(from location: CLLocation, limit: Int = 3) {
    let nearestStops = findNearestBusStops(from: location, limit: limit)
    
    print("\n=== 現在地から近いバス停 ===")
    print("現在地: 緯度 \(location.coordinate.latitude), 経度 \(location.coordinate.longitude)\n")
    
    for (index, stop) in nearestStops.enumerated() {
      let distance = stop.distance(from: location)
      let platformInfo = stop.platformCode != nil ? " (のりば: \(stop.platformCode!))" : ""
      
      print("\(index + 1). \(stop.stopName)\(platformInfo)")
      print("   距離: \(String(format: "%.0f", distance))m")
      print("   座標: 緯度 \(stop.coordinate.latitude), 経度 \(stop.coordinate.longitude)")
      print("   Stop ID: \(stop.stopId)")
      if let desc = stop.stopDesc {
        print("   説明: \(desc)")
      }
      print("")
    }
  }
}
