import 'dart:convert';
import 'dart:io';

import 'package:soup_tailscale/src/io_network_interfaces.dart';
import 'package:test/test.dart';

class _Interface implements NetworkInterface {
  _Interface(this.name, this.index, this.addresses);

  @override
  final String name;
  @override
  final int index;
  @override
  final List<InternetAddress> addresses;
}

void main() {
  test('encodes dart:io interfaces in the SoupSetInterfaces shape', () {
    final json = networkInterfacesToJson([
      _Interface('lo', 1, [InternetAddress('127.0.0.1')]),
      _Interface('wlan0', 3, [
        InternetAddress('192.168.68.20'),
        InternetAddress('fe80::1'),
      ]),
      _Interface('', 4, [InternetAddress('10.0.0.1')]),
    ]);

    expect(json, [
      {
        'name': 'lo',
        'index': 1,
        'mtu': 65536,
        'up': true,
        'broadcast': false,
        'loopback': true,
        'pointToPoint': false,
        'multicast': false,
        'addrs': [
          {'ip': '127.0.0.1', 'prefixLen': 32},
        ],
      },
      {
        'name': 'wlan0',
        'index': 3,
        'mtu': 1500,
        'up': true,
        'broadcast': true,
        'loopback': false,
        'pointToPoint': false,
        'multicast': true,
        'addrs': [
          {'ip': '192.168.68.20', 'prefixLen': 32},
          {'ip': 'fe80::1', 'prefixLen': 128},
        ],
      },
    ]);
  });

  test('lists this host\'s interfaces as JSON', () async {
    final decoded = jsonDecode(await ioNetworkInterfacesJson());
    expect(decoded, isA<List<Object?>>());
  });
}
