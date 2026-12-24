import ActivityKit
import UIKit

@available(iOS 16.2, *)
@MainActor final class ClawActivityManager {
  static let shared = ClawActivityManager()
  private var tail: Task<Void, Never>?
  private var shown = false
  private var latest: ClawTasks.ContentState?

  private init() {
    NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification,
      object: nil, queue: .main) { [weak self] _ in
      Task { @MainActor in self?.enqueue() }
    }
  }

  func apply(_ data: [String: Any]) {
    let count = data["count"] as? Int ?? 0
    latest = count == 0 ? nil : .init(title: data["title"] as? String ?? "OpenClaw",
      count: count, queued: data["queued"] as? Bool ?? false)
    enqueue()
  }

  private func enqueue() {
    let previous = tail
    tail = Task { @MainActor in
      await previous?.value
      let active = Activity<ClawTasks>.activities.filter { $0.activityState == .active || $0.activityState == .stale }
      guard let state = latest else {
        shown = false
        for card in active { await card.end(nil, dismissalPolicy: .immediate) }
        return
      }
      let content = ActivityContent(state: state, staleDate: Date().addingTimeInterval(90))
      if let card = active.first {
        shown = true
        await card.update(content)
        for extra in active.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }
      } else if !shown && UIApplication.shared.applicationState == .active && ActivityAuthorizationInfo().areActivitiesEnabled {
        do {
          _ = try Activity.request(attributes: ClawTasks(), content: content, pushType: nil)
          shown = true
        } catch { NSLog("Claw-Go: Live Activity unavailable: %@", error.localizedDescription) }
      }
    }
  }
}
