import 'package:flutter/material.dart';

class AvatarGroup extends StatelessWidget {
  final List<String?> avatarUrls;
  final double size;
  final int maxDisplay;

  const AvatarGroup({
    Key? key,
    required this.avatarUrls,
    this.size = 32.0,
    this.maxDisplay = 3,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (avatarUrls.isEmpty) return const SizedBox.shrink();

    final displays = avatarUrls.take(maxDisplay).toList();
    final hiddenCount = avatarUrls.length - displays.length;

    return SizedBox(
      height: size,
      width:
          size +
          (displays.length - 1) * (size * 0.6) +
          (hiddenCount > 0 ? size * 0.6 : 0),
      child: Stack(
        children: [
          for (int i = 0; i < displays.length; i++)
            Positioned(
              left: i * (size * 0.6),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: CircleAvatar(
                  radius: size / 2,
                  backgroundImage: displays[i] != null
                      ? NetworkImage(displays[i]!)
                      : null,
                  backgroundColor: Colors.grey.shade300,
                  child: displays[i] == null
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
              ),
            ),
          if (hiddenCount > 0)
            Positioned(
              left: displays.length * (size * 0.6),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: CircleAvatar(
                  radius: size / 2,
                  backgroundColor: Colors.grey.shade400,
                  child: Text(
                    '+$hiddenCount',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
