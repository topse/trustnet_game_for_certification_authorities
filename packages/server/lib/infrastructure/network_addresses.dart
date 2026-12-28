import 'dart:io';

/// Lists the computer's network interfaces.
typedef InterfaceLister = Future<List<NetworkInterface>> Function();

/// Adapters of virtual machines, containers and tunnels, by the names the
/// operating systems give them.
final _virtualAdapter = RegExp(
  r'vethernet|hyper-v|wsl|virtualbox|vbox|vmware|vmnet|docker|^br-|^veth|'
  r'^virbr|^tun|^tap|loopback',
  caseSensitive: false,
);

/// VirtualBox's host-only network, which Windows shows as a plain "Ethernet".
const _virtualBoxSubnet = '192.168.56.';

/// The addresses under which pupils may reach a server on [port], and the one
/// most likely to be right: a private address of a real adapter.
Future<({List<String> all, String preselected})> findGameAddresses(
  int port, {
  InterfaceLister list = _listIPv4,
}) async {
  final found = [
    for (final adapter in await list())
      for (final address in adapter.addresses)
        if (address.type == InternetAddressType.IPv4 &&
            !address.isLoopback &&
            !address.isLinkLocal)
          (adapter: adapter.name, ip: address.address),
  ];
  if (found.isEmpty) {
    final local = 'http://localhost:$port';
    return (all: [local], preselected: local);
  }
  final private = found.where((entry) => _isPrivate(entry.ip));
  final real = private.where(
    (entry) =>
        !_virtualAdapter.hasMatch(entry.adapter) &&
        !entry.ip.startsWith(_virtualBoxSubnet),
  );
  final best = real.firstOrNull ?? private.firstOrNull ?? found.first;
  return (
    all: [for (final entry in found) 'http://${entry.ip}:$port'],
    preselected: 'http://${best.ip}:$port',
  );
}

Future<List<NetworkInterface>> _listIPv4() =>
    NetworkInterface.list(type: InternetAddressType.IPv4);

bool _isPrivate(String ip) {
  final [first, second, ...] = ip.split('.').map(int.parse).toList();
  return first == 10 ||
      (first == 192 && second == 168) ||
      (first == 172 && second >= 16 && second <= 31);
}
