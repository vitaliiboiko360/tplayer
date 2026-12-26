import 'package:material_ui/material_ui.dart';
import 'package:tplayer/page_oneline/page_oneline.dart';
import 'package:tplayer/page_oneline/round_background/round_background.dart';

const double textBlockHeight = 400;

const String testString =
    'Deja que te cuente una historia sobre un pollito. Su nombre es Pollito Tito. Él vive en un gallinero pequeño y normal en un barrio pequeño y normal.';

class TextBlock extends StatefulWidget {
  @override
  State<TextBlock> createState() => TextBlockState();
}

class TextBlockState extends State<TextBlock> with TickerProviderStateMixin {
  BorderSide borderSide = BorderSide(
    color: const Color.fromARGB(50, 158, 158, 158),
    width: 0.0,
  );

  late AnimationController _controller;
  List<Animation<double>> _animations = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _controller.reset();
      }
    });
  }

  Future<void> _playAnimation() async {
    try {
      await _controller.forward().orCancel;
      // await _controller.reverse().orCancel;
    } on TickerCanceled {
      // The animation got canceled, probably because it was disposed of.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RoundBackground(
      width: TextBlockWidth,
      height: textBlockHeight,
      child: Stack(
        children: [
          SizedBox(
            width: TextBlockWidth,
            height: textBlockHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: borderSide, right: borderSide),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.directional(start: 15, end: 10),
                    child: getTextLines(
                      testString,
                      DefaultTextStyle.of(context).style,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget getTextLines(String inputString, TextStyle styleIncoming) {
    List<String> words = inputString.split(' ');
    TextStyle style = styleIncoming.copyWith(
      fontSize: 28,
      fontWeight: FontWeight(500),
    );
    var currentLineLength = 0;
    bool isFirstLine = true;
    var firstLineLengthNoIndent = 0;
    String currentLine = '';
    List<int> lineLengths = [];
    List<String> lineTexts = [];
    List<Widget> lines = [];

    var spaceWidth = _textSizeWidth(' ', style);

    for (var i = 0; i < words.length; i++) {
      String word = words[i];
      var wordWidth = _textSizeWidth(word, style);

      if (i == 0) {
        currentLineLength += _textSizeWidth(firstWordLineIndentation, style);
      }
      if ((currentLineLength + wordWidth + spaceWidth + 1) >
          (TextBlockWidth - sumOfLeftRightPadding)) {
        lineTexts.add(currentLine);

        if (isFirstLine) {
          isFirstLine = false;
          lineLengths.add(firstLineLengthNoIndent - spaceWidth);
        } else {
          lineLengths.add(currentLineLength - spaceWidth);
        }
        currentLine = word;
        currentLine += ' ';
        currentLineLength = wordWidth;
      } else {
        currentLine += word;
        currentLine += ' ';
        currentLineLength += wordWidth;
        currentLineLength += spaceWidth;
        firstLineLengthNoIndent += wordWidth;
        firstLineLengthNoIndent += spaceWidth;
      }
    }
    lineTexts.add(currentLine);
    lineLengths.add(currentLineLength - spaceWidth);

    final lineLengthsSum = lineLengths.reduce((a, b) => a + b);

    double intervalStart = 0;
    for (var i = 0; i < lineLengths.length; i++) {
      var lineLength = lineLengths[i];
      var lineInterval = lineLength / lineLengthsSum;
      _animations.add(
        Tween<double>(begin: 0, end: lineLength.toDouble()).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              intervalStart,
              intervalStart + lineInterval,
              curve: Curves.linear,
            ),
          ),
        ),
      );

      intervalStart = intervalStart + lineInterval;
    }

    for (var i = 0; i < lineTexts.length; i++) {
      var currentLine = lineTexts[i];
      lines.add(
        GestureDetector(
          behavior: .opaque,
          onTap: () {
            _playAnimation();
          },
          child: getTextLine(
            currentLine,
            _animations[i].value,
            i,
            style,
            addIndentation: i == 0,
          ),
        ),
      );
    }

    return Column(children: lines);
  }

  Widget getTextLine(
    String inputString,
    double lineWidth,
    int index,
    TextStyle textStyle, {
    addIndentation = false,
  }) {
    if (addIndentation) {
      return Row(
        spacing: 0,
        children: [
          Text(
            firstWordLineIndentation,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: textStyle,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(inputString, style: textStyle),
              hLine(_animations[index]),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(inputString, style: textStyle),
            hLine(_animations[index]),
          ],
        ),
      ],
    );
  }
}

const firstWordLineIndentation = '\u00A0\u00A0\u00A0';
const sumOfLeftRightPadding = 25;

Size getTextSize(String text, TextStyle style) {
  final TextPainter textPainter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: TextDirection.ltr,
  )..layout(minWidth: 0, maxWidth: double.infinity);
  return textPainter.size;
}

int _textSizeWidth(String text, TextStyle style) =>
    getTextSize(text, style).width.ceil();

Widget hLine(Animation<double> widthAnimated) =>
    Row(children: [CustomPaint(painter: HLinePainter(widthAnimated))]);

class HLinePainter extends CustomPainter {
  HLinePainter(this.widthAnimated) : super(repaint: widthAnimated);
  Animation<double> widthAnimated;
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & Size(widthAnimated.value, 2);
    const RadialGradient gradient = RadialGradient(
      center: Alignment(0.7, -0.6),
      radius: 10,
      colors: <Color>[
        Color(0xFF4A8EFF),
        Color(0xFF4A8EFF),
      ], // Color(0xFFFFFF00),
      stops: <double>[0.4, 1.0],
    );
    Paint paint = Paint()..shader = gradient.createShader(rect);
    RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(2));
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(HLinePainter oldDelegate) => false;
}
