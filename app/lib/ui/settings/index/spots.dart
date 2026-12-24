// The settings index: every settings page and every row on them that a
// person may look for, in one table. A row takes its title from here (the
// `spot:` of SettingsTile and friends), so the page and the index can't drift
// apart; search, page links (`dshgo://open/<id>`) and the guide's paths all
// read the same entries.
//
// Pure data: no page widgets here (they are in settings_pages.dart), so any
// row can import it.

import '../../../l10n/l10n.dart';

/// A piece of UI text, resolved in a given language.
typedef Label = String Function(L10n l10n);

/// How often people come for it; a search tie goes to the more frequent.
enum Freq {
  high(5),
  medium(2),
  low(0);

  const Freq(this.bonus);

  /// What it adds to a search score.
  final int bonus;
}

/// When a page or row is there. Search still lists it otherwise, with the
/// reason in place of its path, and opens the page it would be on.
enum SpotCondition {
  /// Only with this phone's engine in use.
  localHost,

  /// Only while 手机操控 is on.
  phoneControlOn,

  /// Not in 网页模式 (the native chat takes the question).
  nativeUi,

  /// Only when the host's engine has the setting.
  engineField,

  /// Only with a conversation open.
  openChat,

  /// Only with animations on.
  animationsOn,

  /// Only in builds that come with a Workshop.
  workshopBuilt,

  /// Only while 精简模式 hasn't put the pet away.
  petsShown,

  /// Only while 精简模式 hasn't put 社区 away.
  communityShown;

  String label(L10n l10n) => switch (this) {
    localHost => l10n.searchNeedsLocal,
    phoneControlOn => l10n.searchNeedsPhoneControl,
    nativeUi => l10n.searchNeedsNativeUi,
    engineField => l10n.searchNeedsEngineField,
    openChat => l10n.searchNeedsChat,
    animationsOn => l10n.searchNeedsAnimations,
    workshopBuilt => l10n.searchNeedsWorkshop,
    petsShown || communityShown => l10n.searchNeedsSlimShown,
  };
}

/// The settings pages, each with one home: its [SettingsPageMeta.parent].
enum SettingsPageId {
  hub,
  models,
  permission,
  personalization,
  replyPrefs,
  agentPresets,
  phone,
  phoneAppRules,
  phoneAlwaysAllow,
  phoneAndroidShell,
  phoneDnd,
  phoneSkills,
  phoneUnlocks,
  systemActions,
  linuxEnvironment,
  webSearch,
  media,
  plugins,
  appearance,
  pets,
  interface,
  notifications,
  voice,
  voiceReading,
  performance,
  background,
  systemAccess,
  privacy,
  sharedLinks,
  engine,
  remote,
  engineParams,
  subagent,
  agentLoop,
  shell,
  pluginInventory,
  allFeatures,
  diagnostics,
  about,
  account,
}

/// One engine setting a spot anchors: the field [key] in any of [namespaces]
/// (shell settings live in `bash-sandbox` or `pwsh-sandbox`).
class SpotField {
  const SpotField(this.namespaces, this.key);

  final List<String> namespaces;
  final String key;

  bool matches(String ns, List<String> path) => path.length == 1 && path.single == key && namespaces.contains(ns);
}

/// One row (or one section of a page) a person may look for.
class SettingSpot {
  const SettingSpot(
    this.id, {
    required this.page,
    required this.title,
    this.group,
    this.keywords,
    this.ohosKeywords,
    this.freq = Freq.low,
    this.link,
    this.condition,
    this.opens,
    this.field,
    this.altTitle,
    this.ohosTitle,
    this.androidOnly = false,
    this.ohosOnly = false,
    this.iosToo = false,
    this.iosLacks = false,
  });

  /// Stable, unique: `phone-confirm`, `page:phone`.
  final String id;

  /// The page it is on.
  final SettingsPageId page;
  final Label title;

  /// The hub group, when [page] is the hub.
  final Label? group;

  /// Comma-separated synonyms and old names (search_{zh,en}.arb).
  final Label? keywords;

  /// In place of [keywords] where they name what HarmonyOS doesn't have.
  final Label? ohosKeywords;
  final Freq freq;

  /// `dshgo://open/<link>` opens [page] at this row.
  final String? link;
  final SpotCondition? condition;

  /// The page this row opens: an entry row.
  final SettingsPageId? opens;

  /// The engine setting it shows, on pages drawn from the engine's schema.
  final SpotField? field;

  /// The title the row shows in its other state (安全模式: 以安全模式启动 /
  /// 恢复正常模式).
  final Label? altTitle;

  /// In place of [title] where the row has another name on HarmonyOS.
  final Label? ohosTitle;

  /// The title on this OS, for what lists the spot away from its row.
  Label titleOn({required bool harmony}) => harmony ? ohosTitle ?? title : title;

  /// Android's own, on a page that isn't ([SettingsIndex.androidOnly]).
  final bool androidOnly;

  /// HarmonyOS's own ([SettingsPageMeta.ohosOnly]).
  final bool ohosOnly;

  /// One of [androidOnly]'s that iOS has as well: only HarmonyOS goes without.
  final bool iosToo;

  /// What Android and HarmonyOS have and iOS doesn't (a picture shortcut, the
  /// refresh rate, the rescue profile).
  final bool iosLacks;

  bool get isEntry => opens != null;
}
