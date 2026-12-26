import 'package:material_ui/material_ui.dart';

extension StringCasingExtension on String {
  String toCapitalized() =>
      isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : '';

  String toTitleCase() => replaceAll(
    RegExp(' +'),
    ' ',
  ).split(' ').map((str) => str.toCapitalized()).join(' ');
}

const double imageEdge = 220;

class TextTitleTile extends StatefulWidget {
  TextTitleTile(this.title, this.isEvenOrOdd, {super.key});
  String title;
  bool isEvenOrOdd;
  @override
  State<StatefulWidget> createState() => _TextTitleTileState();
}

class _TextTitleTileState extends State<TextTitleTile> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .directional(top: 5, bottom: 5),
      child: SizedBox(
        height: imageEdge,
        child: Row(
          mainAxisSize: .min,
          mainAxisAlignment: .start,
          crossAxisAlignment: .center,
          children: widget.isEvenOrOdd
              ? [TitleText(widget.title.toTitleCase()), ImagePlaceholder()]
              : [ImagePlaceholder(), TitleText(widget.title)],
        ),
      ),
    );
  }
}

class TitleText extends StatelessWidget {
  TitleText(this.text);
  String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .directional(start: 10, end: 10),
      child: Text(text, style: TextStyle(fontSize: 26)),
    );
  }
}

class ImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(imageEdge, imageEdge),
      painter: ImagePlaceholderPainter(),
    );
  }
}

class ImagePlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & Size(imageEdge, imageEdge),
      .circular(imageEdge / 10),
    );

    final paint = Paint()
      ..strokeWidth = 1
      ..color = const Color.fromARGB(94, 172, 214, 248);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
