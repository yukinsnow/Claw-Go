// Which conversations want the person's attention, for the drawer's markers
// and its 待确认 / 未读 filters:
//
// * pending — an approval, plan review or question waits on them. Source:
//   the mux's pending host requests (`approval/request` and
//   `user-questions/request` waterfalls the Host redelivers to every new
//   connection until answered), the same state the notifications use.
//   Subagent requests count for their top-level conversation, like the
//   official sidebar's `pendingInteraction` marker.
// * unread — a conversation moved on since the person last looked at it
//   (the official "未读完成提醒"). This phone remembers, per host, the
//   activity time it last saw of each conversation; everything already there
//   the first time counts as seen.

import '../l10n/l10n.dart';

/// What a conversation waits for, strongest first.
enum PendingKind {
  approval,
  plan,
  question;

  /// The row's marker text.
  String get label => switch (this) {
    approval => appL10n.stateCordisPending,
    plan => appL10n.statePlanPending,
    question => appL10n.stateQuestionPending,
  };
}
