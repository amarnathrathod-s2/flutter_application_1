import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class AvatarDisplay extends StatelessWidget {
  final String? avatarUrl;
  final double size;
  final VoidCallback? onTap;

  const AvatarDisplay({
    Key? key,
    this.avatarUrl,
    this.size = 100,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.deepPurple, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipOval(
          child: avatarUrl != null
              ? ClipOval(
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Model viewer will render the GLB model.
                        ModelViewer(
                          src: avatarUrl!,
                          alt: 'User avatar',
                          ar: true,
                          autoRotate: true,
                          cameraControls: true,
                          backgroundColor: const Color(0x00000000),
                        ),
                        // overlay to preserve circular appearance
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Container(
                  color: Colors.grey[200],
                  child: Icon(
                    Icons.person_add,
                    size: size * 0.4,
                    color: Colors.grey[600],
                  ),
                ),
        ),
      ),
    );
  }
}