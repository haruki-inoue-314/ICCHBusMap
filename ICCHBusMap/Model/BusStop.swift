import Foundation
import CoreLocation

struct BusStop: Decodable {
  let stopId: String
  let stopName: String
  let stopDesc: String?
  let platformCode: String?
  let coordinate: CLLocationCoordinate2D
  
  enum CodingKeys: String, CodingKey {
    case type
    case properties
    case geometry
  }
  
  enum PropertiesKeys: String, CodingKey {
    case stopId = "stop_id"
    case stopName = "stop_name"
    case stopDesc = "stop_desc"
    case platformCode = "platform_code"
  }
  
  enum GeometryKeys: String, CodingKey {
    case type
    case coordinates
  }
  
  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    
    let properties = try container.nestedContainer(keyedBy: PropertiesKeys.self, forKey: .properties)
    stopId = try properties.decode(String.self, forKey: .stopId)
    stopName = try properties.decode(String.self, forKey: .stopName)
    stopDesc = try? properties.decode(String.self, forKey: .stopDesc)
    platformCode = try? properties.decode(String.self, forKey: .platformCode)
    
    let geometry = try container.nestedContainer(keyedBy: GeometryKeys.self, forKey: .geometry)
    let coordinates = try geometry.decode([Double].self, forKey: .coordinates)
    
    self.coordinate = CLLocationCoordinate2D(
      latitude: coordinates[1],
      longitude: coordinates[0]
    )
  }
  
  func distance(from location: CLLocation) -> CLLocationDistance {
    let busStopLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
    return location.distance(from: busStopLocation)
  }
}

struct BusStopCollection: Decodable {
  let features: [BusStop]
  
  enum CodingKeys: String, CodingKey {
    case features
  }
}
