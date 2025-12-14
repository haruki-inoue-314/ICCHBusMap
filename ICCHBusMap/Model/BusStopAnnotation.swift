import Foundation
import MapLibre

class BusStopAnnotation: NSObject, MLNAnnotation {
  let busStop: BusStop

  var coordinate: CLLocationCoordinate2D {
    return busStop.coordinate
  }

  var title: String? {
    return busStop.stopName
  }

  var subtitle: String? {
    if let platformCode = busStop.platformCode {
      return "のりば: \(platformCode)"
    }
    return nil
  }

  init(busStop: BusStop) {
    self.busStop = busStop
    super.init()
  }
}
