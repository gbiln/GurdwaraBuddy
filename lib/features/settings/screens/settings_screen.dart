import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final ctl = ref.read(authControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              title: Text(user.name),
              subtitle: Text('${user.email}\n${user.phone}'),
              isThreeLine: true,
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.download_rounded),
            title: Text('On-device models'),
            subtitle: Text(
                'Download Whisper ASR and Gemma 3 for fully offline use'),
          ),
          const ListTile(
            leading: Icon(Icons.translate_rounded),
            title: Text('Language preferences'),
            subtitle: Text('Choose translation source (SGGS, Sant Khalsa)'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('About Gurdwara Buddy'),
            subtitle:
                Text('Version 0.1.0 · Built with love, seva, and Flutter'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Log out'),
            onTap: () async {
              await ctl.logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}
