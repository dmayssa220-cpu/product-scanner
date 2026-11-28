import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snap) {
        final results = snap.data;
        final offline = results != null && results.every((r) => r == ConnectivityResult.none);
        if (!offline) return const SizedBox.shrink();
        return Material(
          color: Colors.orange.shade800,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off, size: 16, color: Colors.white),
                SizedBox(width: 8),
                Text('Hors-ligne — contenu en cache', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        );
      },
    );
  }
}