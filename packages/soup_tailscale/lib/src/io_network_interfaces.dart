import 'dart:convert';
import 'dart:io';

/// The interface list [NativeTailscaleClient] pushes to libtailscale, read
/// from `dart:io` for hosts without Android's `NetworkInterface` bridge
/// (webOS).
///
/// libtailscale only uses it when Go can't read the kernel's list itself
/// (see native/soup_interfaces_linux.go). `dart:io` has no MTU, flags or
/// netmask, so listed interfaces count as up, non-loopback ones as broadcast
/// and multicast capable, and each address gets a host-length prefix: netmon
/// ignores addresses without one when it picks the node's local endpoints.
Future<String> ioNetworkInterfacesJson() async {
  final interfaces = await NetworkInterface.list(
    includeLoopback: true,
    includeLinkLocal: true,
  );
  return jsonEncode(networkInterfacesToJson(interfaces));
}

/// [ioNetworkInterfacesJson]'s encoding, split out for tests.
List<Map<String, Object>> networkInterfacesToJson(
  Iterable<NetworkInterface> interfaces,
) {
  return [
    for (final interface in interfaces)
      if (interface.name.isNotEmpty) _interfaceJson(interface),
  ];
}

Map<String, Object> _interfaceJson(NetworkInterface interface) {
  final loopback =
      interface.addresses.isNotEmpty &&
      interface.addresses.every((address) => address.isLoopback);
  return {
    'name': interface.name,
    'index': interface.index,
    'mtu': loopback ? 65536 : 1500,
    'up': true,
    'broadcast': !loopback,
    'loopback': loopback,
    'pointToPoint': false,
    'multicast': !loopback,
    'addrs': [
      for (final address in interface.addresses)
        {
          'ip': address.address,
          'prefixLen': address.type == InternetAddressType.IPv4 ? 32 : 128,
        },
    ],
  };
}
