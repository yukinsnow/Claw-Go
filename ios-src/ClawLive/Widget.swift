import ActivityKit
import SwiftUI
import WidgetKit

@main struct ClawLive: Widget {
  private func status(_ context: ActivityViewContext<ClawTasks>) -> String {
    context.isStale ? "待同步" : (context.state.queued ? "排队中" : "处理中")
  }
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: ClawTasks.self) { context in
      HStack(spacing: 12) {
        Text("🦞").font(.largeTitle)
        VStack(alignment: .leading, spacing: 5) {
          Text("Claw-Go · \(status(context))").font(.subheadline.bold()).foregroundStyle(.red)
          Text(context.state.title).font(.headline).lineLimit(2).privacySensitive()
        }
        Spacer()
        Text("\(context.state.count) 个会话").font(.caption.bold()).padding(8)
          .background(.red.opacity(0.14), in: Capsule())
      }.padding(16)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) { Text("🦞 Claw-Go").bold() }
        DynamicIslandExpandedRegion(.trailing) { Text("\(status(context)) · \(context.state.count)").foregroundStyle(.red) }
        DynamicIslandExpandedRegion(.bottom) { Text(context.state.title).lineLimit(2).privacySensitive() }
      } compactLeading: { Text("🦞") } compactTrailing: {
        Text(context.isStale ? "…" : String(context.state.count)).foregroundStyle(.red)
      } minimal: { Text(context.isStale ? "…" : "🦞") }
    }
  }
}
