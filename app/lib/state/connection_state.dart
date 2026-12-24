import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/ssh/ssh_transport.dart';

/// Opens SSH connections (dartssh2); tests swap in a fake server.
final sshTransportFactoryProvider = Provider<SshTransportFactory>((ref) => DartSshTransport.connect);
