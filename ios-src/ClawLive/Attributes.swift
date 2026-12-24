import ActivityKit

@available(iOS 16.2, *)
struct ClawTasks: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    let title: String
    let count: Int
    let queued: Bool
  }
}
