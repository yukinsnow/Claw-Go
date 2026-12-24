import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/settings/settings_widgets.dart';
import '../ui/shell/page_frame.dart';
import 'feature_data.dart';

Map usageMap(Object? value) => value is Map ? value : const {};

List<Map> usageRows(Object? value) => value is List ? value.whereType<Map>().toList() : const [];

String usageNumber(Object? value) {
  if (value is! num || !value.isFinite) return appL10n.ocUsageUnknown;
  if (value == value.roundToDouble()) return value.toInt().toString();
  final fixed = value.toStringAsFixed(4);
  return fixed.contains('e') ? fixed : fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

bool usagePartial(Map result) {
  final cache = usageMap(result['cacheStatus']);
  return result['partial'] != null ||
      ['partial', 'computing', 'stale'].contains(cache['status']) ||
      ['pendingFiles', 'staleFiles'].any((key) => cache[key] is num && cache[key] > 0) ||
      usageRows(result['sessions'])
          .any((row) => row['computing'] == true || usageMap(row['usage'])['refreshing'] == true);
}

/// `12-24 13:07` on this device's clock.
String usageTime(num ms) {
  final t = DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  String two(int n) => '$n'.padLeft(2, '0');
  return '${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}

String usageBytes(Object? raw) {
  if (raw is! num || !raw.isFinite || raw < 0) return appL10n.ocUsageUnknown;
  const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
  var value = raw.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    unit++;
    value /= 1024;
  }
  return '${value.toStringAsFixed(unit == 0 ? 0 : 2)} ${units[unit]}';
}

Future<UsageResult> _plugin(GatewayFeatureScope scope, String plugin, String action) async {
  try {
    final raw = await scope.read('plugins.sessionAction', {
      'pluginId': plugin,
      'actionId': action,
      'payload': <String, dynamic>{},
    });
    if (raw is! Map || raw['ok'] != true || raw['result'] is! Map) return const UsageResult(null, true);
    final data = raw['result'] as Map;
    if (data['ok'] != true) return const UsageResult(null, true);
    return UsageResult(data, false);
  } catch (_) {
    return const UsageResult(null, true);
  }
}

/// Compact API wallet balances in Settings; the full page adds usage/subscriptions.
class GatewayApiQuotaSummary extends StatefulWidget {
  const GatewayApiQuotaSummary({super.key, required this.scope});
  final GatewayFeatureScope scope;
  @override
  State<GatewayApiQuotaSummary> createState() => _GatewayApiQuotaSummaryState();
}

class _GatewayApiQuotaSummaryState extends State<GatewayApiQuotaSummary> {
  Future<UsageResult>? result;

  @override
  void didUpdateWidget(GatewayApiQuotaSummary old) {
    super.didUpdateWidget(old);
    // Settings already listens to the controller. Drop the old host's value
    // on disconnect, even when reconnecting does not replace the controller.
    if (!widget.scope.current ||
        old.scope.controller != widget.scope.controller ||
        old.scope.epoch != widget.scope.epoch) {
      result = null;
    }
  }

  void openUsage() {
    final scope = widget.scope;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GatewayUsagePage(
          scope: scope,
          initialWallets: result,
          onWalletRefresh: (next) {
            if (!mounted || !scope.current) return;
            setState(() {
              result = next;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!widget.scope.current) {
      return Padding(padding: const EdgeInsets.all(16), child: Text(l.ocDisconnected));
    }
    result ??= _plugin(widget.scope, 'api-usage', 'summary');
    return Column(
      children: [
        balances(context),
        SettingsTile(
          icon: Icons.bar_chart_rounded,
          title: l.ocUsageTitle,
          subtitle: l.ocUsageSummary,
          onTap: openUsage,
        ),
      ],
    );
  }

  Widget balances(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<UsageResult>(
      future: result,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator());
        }
        final value = snapshot.data;
        if (value == null || value.failed || value.data == null) {
          return Padding(padding: const EdgeInsets.all(16), child: Text(l.ocUsageFailed));
        }
        final providers = usageRows(value.data!['providers']);
        if (providers.isEmpty) return Padding(padding: const EdgeInsets.all(16), child: Text(l.ocFeatureEmpty));
        return Column(
          children: [
            for (final p in providers)
              ListTile(
                dense: true,
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text('${p['label'] ?? p['id'] ?? ''}'),
                subtitle: Text(
                  p['status'] != 'ok'
                      ? l.ocUsageFailed
                      : p['balance'] is! num
                      ? l.ocUsageUnknown
                      : '${p['balanceLabel'] is String && (p['balanceLabel'] as String).isNotEmpty ? p['balanceLabel'] : l.ocUsageBalance} · ${usageNumber(p['balance'])} ${p['currency'] ?? ''}',
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Independent results: a missing optional plugin cannot hide Gateway accounting.
class UsageResult {
  const UsageResult(this.data, this.failed);
  final Map? data;
  final bool failed;
}

class GatewayUsagePage extends StatefulWidget {
  const GatewayUsagePage({super.key, required this.scope, this.initialWallets, this.onWalletRefresh});
  final Future<UsageResult>? initialWallets;
  final ValueChanged<Future<UsageResult>>? onWalletRefresh;
  final GatewayFeatureScope scope;
  @override
  State<GatewayUsagePage> createState() => _GatewayUsagePageState();
}

class _GatewayUsagePageState extends State<GatewayUsagePage> {
  String range = '7d';
  late Future<UsageResult> wallets, accounting, oracleSnapshot, oracleAccount;
  @override
  void initState() {
    super.initState();
    widget.scope.controller.addListener(changed);
    reload(initial: true);
  }

  void changed() {
    if (mounted && !widget.scope.current) setState(() {});
  }

  @override
  void dispose() {
    widget.scope.controller.removeListener(changed);
    super.dispose();
  }

  Future<UsageResult> readAccounting() async {
    try {
      // Keep full byModel; projection:overview omits it.
      final raw = await widget.scope.read('sessions.usage', {
        'agentScope': 'all',
        'range': range,
        'mode': 'utc',
        'limit': 1,
      });
      if (raw is Map && raw['aggregates'] is Map && raw['totals'] is Map) return UsageResult(raw, false);
    } catch (_) {
      // Never render error bodies, URLs, account identifiers or tokens.
    }
    return const UsageResult(null, true);
  }

  void reload({bool initial = false}) {
    wallets = (initial ? widget.initialWallets : null) ?? _plugin(widget.scope, 'api-usage', 'summary');
    if (!initial) widget.onWalletRefresh?.call(wallets);
    accounting = readAccounting();
    oracleSnapshot = _plugin(widget.scope, 'oracle-usage', 'snapshot');
    oracleAccount = _plugin(widget.scope, 'oracle-usage', 'account');
  }

  Widget note(String text) => Padding(padding: const EdgeInsets.all(16), child: Text(text));
  Widget section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
  Widget metric(String label, Object? value, {String suffix = ''}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Text('$label: ${usageNumber(value)}${value is num ? suffix : ''}'),
  );
  Widget card(String title, List<Widget> children) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  );
  Widget result(Future<UsageResult> future, bool plugin) => FutureBuilder<UsageResult>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final value = snapshot.data;
      if (value == null || value.failed || value.data == null) {
        return note(plugin ? context.l10n.ocUsagePluginMissing : context.l10n.ocUsageFailed);
      }
      return plugin ? walletView(value.data!) : modelView(value.data!);
    },
  );
  Widget walletView(Map data) {
    final l = context.l10n;
    final providers = usageRows(data['providers']), subscriptions = usageRows(data['subscriptions']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data['updatedMs'] is num) note('${l.ocUsageUpdated}: ${usageTime(data['updatedMs'] as num)}'),
        for (final p in providers)
          card('${p['label'] ?? p['id'] ?? ''}', [
            if (p['status'] != 'ok')
              Text(l.ocUsageFailed)
            else ...[
              if (p['valid'] == false) Text(l.ocUsageBlocked),
              metric('${l.ocUsageBalance} (${p['currency'] ?? l.ocUsageUnknown})', p['balance']),
              if (p['planName'] is String && (p['planName'] as String).isNotEmpty) Text('${p['planName']}'),
              if (p['mode'] == 'available' || p['mode'] == 'unavailable')
                Text(l.ocUsageNoDetail)
              else ...[
                metric('${l.ocUsageToday} · ${l.ocUsageRequests}', p['todayRequests']),
                metric('${l.ocUsageToday} · Tokens', p['todayTokens']),
                metric('${l.ocUsageToday} · ${p['currency'] ?? ''}', p['todayCost']),
                metric('${l.ocUsageTotal} · ${l.ocUsageRequests}', p['totalRequests']),
                metric('${l.ocUsageTotal} · Tokens', p['totalTokens']),
                metric('${l.ocUsageTotal} · ${p['currency'] ?? ''}', p['totalCost']),
              ],
            ],
          ]),
        for (final s in subscriptions)
          card('${s['label'] ?? s['provider'] ?? ''}', [
            Text(l.ocUsageSubscription),
            if (s['status'] != 'ok')
              Text(l.ocUsageFailed)
            else ...[
              if (s['plan'] is String) Text('${s['plan']}'),
              if (s['allowed'] == false) Text(l.ocUsageBlocked),
              for (final w in usageRows(s['windows'])) ...[
                metric('${w['label'] ?? ''} · ${l.ocUsageUsed}', w['usedPercent'], suffix: '%'),
                if (w['usedPercent'] is num && (w['usedPercent'] as num).isFinite)
                  LinearProgressIndicator(value: ((w['usedPercent'] as num) / 100).clamp(0.0, 1.0).toDouble()),
                Text(
                  '${l.ocUsageReset}: ${w['resetAt'] is num && w['resetAt'] > 0 ? usageTime(w['resetAt'] as num) : l.ocUsageUnknown}',
                ),
              ],
              for (final m in usageRows(s['models']))
                Text('${m['model'] ?? ''}: ${m['available'] == true ? '✓' : '—'}'),
            ],
          ]),
        if (providers.isEmpty && subscriptions.isEmpty) note(l.ocFeatureEmpty),
      ],
    );
  }

  Widget oracleResult(Future<UsageResult> future, {required bool account}) => FutureBuilder<UsageResult>(
    future: future,
    builder: (context, snapshot) {
      final l = context.l10n;
      final title = account ? l.ocOracleAccount : l.ocOracleHost;
      if (snapshot.connectionState != ConnectionState.done) {
        return card(title, [const LinearProgressIndicator()]);
      }
      final data = snapshot.data?.data;
      if (data == null) return note('$title · ${l.ocUsageFailed}');
      if (!account) {
        return card('$title · ${data['name'] ?? 'Oracle Cloud'}', [
          if (data['shape'] != null) Text('${data['shape']} · ${data['region'] ?? ''}'),
          metric('OCPU', data['ocpu']),
          metric(l.ocOracleMemory, data['memGB'], suffix: ' GB'),
          Text('${l.ocOracleRx}: ${usageBytes(data['monthRx'])}'),
          Text('${l.ocOracleTx}: ${usageBytes(data['monthTx'])}'),
        ]);
      }
      return Column(
        children: [
          card(title, [
            metric(l.ocOracleCost, data['monthCost'], suffix: ' ${data['currency'] ?? 'USD'}'),
            metric(l.ocOracleInstances, data['instanceCount']),
            metric('OCPU', data['totalOcpu']),
            metric(l.ocOracleMemory, data['totalMemGB'], suffix: ' GB'),
            metric(l.ocOracleStorage, data['bootVolumeGB'], suffix: ' GB'),
          ]),
          for (final instance in usageRows(data['instances']))
            card('${instance['name'] ?? l.ocOracleHost}', [
              Text('${instance['shape'] ?? ''} · ${instance['state'] ?? ''}'),
              metric('OCPU', instance['ocpu']),
              metric(l.ocOracleMemory, instance['memGB'], suffix: ' GB'),
            ]),
        ],
      );
    },
  );

  List<Widget> totals(Map totals) {
    final l = context.l10n;
    final unavailable = usageMap(totals['usageReport'])['state'] == 'unavailable';
    return [
      if (unavailable) Text(l.ocUsagePartial),
      metric('Tokens', unavailable ? null : totals['totalTokens']),
      metric(l.ocUsageInput, unavailable ? null : totals['input']),
      metric(l.ocUsageOutput, unavailable ? null : totals['output']),
      metric(l.ocUsageCache, unavailable ? null : totals['cacheRead']),
      metric(l.ocUsageCost, unavailable ? null : totals['totalCost']),
      if (totals['missingCostEntries'] is num && totals['missingCostEntries'] > 0) Text(l.ocUsageMissingCost),
    ];
  }

  Widget modelView(Map data) {
    final l = context.l10n, rows = usageRows(usageMap(data['aggregates'])['byModel']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        note('${l.ocUsagePeriod}: ${data['startDate'] ?? '—'} → ${data['endDate'] ?? '—'}'),
        if (usagePartial(data)) note(l.ocUsagePartial),
        card(l.ocUsageTotal, totals(usageMap(data['totals']))),
        for (final row in rows)
          card(
            '${row['provider'] ?? l.ocUsageUnknown} / ${row['model'] ?? l.ocUsageUnknown}',
            totals(usageMap(row['totals'])),
          ),
        if (rows.isEmpty) note(l.ocUsageEmpty),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppPage.list(
      title: l.ocUsageTitle,
      children: [
        note(l.ocUsageScope),
        if (!widget.scope.current)
          note(l.ocFeatureScopeChanged)
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final item in [('7d', l.ocUsage7d), ('30d', l.ocUsage30d), ('90d', l.ocUsage90d)])
                  ChoiceChip(
                    label: Text(item.$2),
                    selected: range == item.$1,
                    onSelected: (selected) {
                      if (selected && range != item.$1) {
                        setState(() {
                          range = item.$1;
                          accounting = readAccounting();
                        });
                      }
                    },
                  ),
                TextButton.icon(
                  key: const ValueKey('usage-refresh'),
                  icon: const Icon(Icons.refresh),
                  label: Text(l.ocUsageRefresh),
                  onPressed: () => setState(reload),
                ),
              ],
            ),
          ),
          section(l.ocUsageWallets),
          result(wallets, true),
          // Optional plugin: say nothing about it on Gateways that lack it.
          FutureBuilder<List<UsageResult>>(
            future: Future.wait([oracleSnapshot, oracleAccount]),
            builder: (context, snapshot) => snapshot.data?.any((r) => !r.failed) != true
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      section('Oracle Cloud'),
                      oracleResult(oracleSnapshot, account: false),
                      oracleResult(oracleAccount, account: true),
                    ],
                  ),
          ),
          section(l.ocUsageModels),
          result(accounting, false),
        ],
      ],
    );
  }
}
