import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';

class TripMembersScreen extends ConsumerWidget {
  const TripMembersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('旅程成員')),
      body: membersAsync.when(
        data: (members) => ListView.separated(
          padding: const EdgeInsets.all(16.0),
          itemCount: members.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final member = members[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.secondaryLight,
                backgroundImage:
                    member.avatarUrl != null &&
                        member.avatarUrl!.startsWith('http')
                    ? NetworkImage(member.avatarUrl!)
                    : null,
                onBackgroundImageError:
                    (member.avatarUrl != null &&
                        member.avatarUrl!.startsWith('http'))
                    ? (exception, stackTrace) =>
                          print('Avatar error: $exception')
                    : null,
                child: (member.avatarUrl == null || member.avatarUrl!.isEmpty)
                    ? Text(
                        member.name.substring(0, 1),
                        style: const TextStyle(color: Colors.white),
                      )
                    : null,
              ),
              title: Text(
                member.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  if (member.phone != null) Text(member.phone!),
                  Text('${member.id}@tokyo.app'), // Placeholder email
                ],
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
