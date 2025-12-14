import Foundation

struct StopTime {
    let tripId: String
    let arrivalTime: String
    let departureTime: String
    let stopId: String
    let stopSequence: Int
    let stopHeadsign: String?
}

struct BusSchedule {
    let departureTime: String
    let headsign: String
    let routeShortName: String
    let routeLongName: String
}
