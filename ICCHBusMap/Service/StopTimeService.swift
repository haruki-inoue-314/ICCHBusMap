import Foundation

class StopTimeService {
  
  private var stopTimes: [StopTime] = []
  private var trips: [String: String] = [:] // trip_id -> route_id
  private var routes: [String: (shortName: String, longName: String)] = [:] // route_id -> (short_name, long_name)
  
  init() {
    loadRoutes()
    loadTrips()
    loadStopTimes()
  }
  
  private func loadRoutes() {
    guard let url = Bundle.main.url(forResource: "routes", withExtension: "txt", subdirectory: "GTFS"),
          let content = try? String(contentsOf: url, encoding: .utf8) else {
      return
    }
    
    let lines = content.components(separatedBy: .newlines)
    guard lines.count > 1 else { return }
    
    // Skip header
    for line in lines.dropFirst() {
      let columns = parseCSVLine(line)
      guard columns.count >= 4 else { continue }
      
      let routeId = columns[0]
      let routeShortName = columns[2]
      let routeLongName = columns[3]
      
      routes[routeId] = (routeShortName, routeLongName)
    }
  }
  
  private func loadTrips() {
    guard let url = Bundle.main.url(forResource: "trips", withExtension: "txt", subdirectory: "GTFS"),
          let content = try? String(contentsOf: url, encoding: .utf8) else {
      return
    }
    
    let lines = content.components(separatedBy: .newlines)
    guard lines.count > 1 else { return }
    
    // Skip header
    for line in lines.dropFirst() {
      let columns = parseCSVLine(line)
      guard columns.count >= 3 else { continue }
      
      let routeId = columns[0]
      let tripId = columns[2]
      
      trips[tripId] = routeId
    }
  }
  
  private func loadStopTimes() {
    guard let url = Bundle.main.url(forResource: "stop_times", withExtension: "txt", subdirectory: "GTFS"),
          let content = try? String(contentsOf: url, encoding: .utf8) else {
      return
    }
    
    let lines = content.components(separatedBy: .newlines)
    guard lines.count > 1 else { return }
    
    // Skip header
    for line in lines.dropFirst() {
      let columns = parseCSVLine(line)
      guard columns.count >= 6 else { continue }
      
      let tripId = columns[0]
      let arrivalTime = columns[1]
      let departureTime = columns[2]
      let stopId = columns[3]
      let stopSequence = Int(columns[4]) ?? 0
      let stopHeadsign = columns[5].isEmpty ? nil : columns[5]
      
      let stopTime = StopTime(
        tripId: tripId,
        arrivalTime: arrivalTime,
        departureTime: departureTime,
        stopId: stopId,
        stopSequence: stopSequence,
        stopHeadsign: stopHeadsign
      )
      
      stopTimes.append(stopTime)
    }
  }
  
  private func parseCSVLine(_ line: String) -> [String] {
    var result: [String] = []
    var current = ""
    var inQuotes = false
    
    for char in line {
      if char == "\"" {
        inQuotes.toggle()
      } else if char == "," && !inQuotes {
        result.append(current)
        current = ""
      } else {
        current.append(char)
      }
    }
    result.append(current)
    
    return result
  }
  
  func getUpcomingSchedules(for stopId: String, limit: Int = 3) -> [BusSchedule] {
    let now = Date()
    let calendar = Calendar.current
    let currentHour = calendar.component(.hour, from: now)
    let currentMinute = calendar.component(.minute, from: now)
    let currentTimeInMinutes = currentHour * 60 + currentMinute
    
    // Filter stop times for this stop and upcoming times
    let matchingStopTimes = stopTimes.filter { $0.stopId == stopId }
    
    var schedules: [BusSchedule] = []
    
    for stopTime in matchingStopTimes {
      let timeComponents = stopTime.departureTime.split(separator: ":").compactMap { Int($0) }
      guard timeComponents.count >= 2 else { continue }
      
      var hour = timeComponents[0]
      let minute = timeComponents[1]
      
      // Handle times past midnight (e.g., 25:00)
      if hour >= 24 {
        hour -= 24
      }
      
      let timeInMinutes = hour * 60 + minute
      
      // Only include upcoming times
      guard timeInMinutes >= currentTimeInMinutes else { continue }
      
      // Get route info
      guard let routeId = trips[stopTime.tripId],
            let routeInfo = routes[routeId] else { continue }
      
      let headsign = stopTime.stopHeadsign ?? ""
      
      let schedule = BusSchedule(
        departureTime: stopTime.departureTime,
        headsign: headsign,
        routeShortName: routeInfo.shortName,
        routeLongName: routeInfo.longName
      )
      
      schedules.append(schedule)
    }
    
    // Sort by departure time and take the first 'limit' items
    schedules.sort { $0.departureTime < $1.departureTime }
    
    return Array(schedules.prefix(limit))
  }
}
