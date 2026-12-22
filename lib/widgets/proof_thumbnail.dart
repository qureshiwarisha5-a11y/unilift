import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class ProofThumbnail extends StatelessWidget {
  final Uint8List? bytes;
  final double width;
  final double height;

  const ProofThumbnail({
    super.key,
    required this.bytes,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: bytes == null
          ? null
          : () => showDialog<void>(
                context: context,
                builder: (_) => Dialog(
                  child: InteractiveViewer(
                    child: Image.memory(bytes!, fit: BoxFit.contain),
                  ),
                ),
              ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: bytes == null
            ? Container(
                width: width,
                height: height,
                color: const Color(0xFFF2F4F7),
                child: const Icon(Icons.image_not_supported_outlined),
              )
            : Image.memory(
                bytes!,
                width: width,
                height: height,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}
