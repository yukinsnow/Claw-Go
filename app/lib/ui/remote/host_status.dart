import 'package:flutter/material.dart';

import '../../state/hosts_state.dart';
import '../theme/app_icons.dart';

IconData hostKindIcon(HostKind kind) => switch (kind) {
  HostKind.local => AppIcons.thisPhone,
  HostKind.ssh => AppIcons.sshHost,
  HostKind.relay => AppIcons.computer,
};
