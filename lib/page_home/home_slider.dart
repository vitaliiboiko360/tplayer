import 'package:material_ui/material_ui.dart';
import 'package:tplayer/page_home/home.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tplayer/page_home/home_slider_content.dart';

class HomeSlider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(child: SlideHolder());
  }
}

class SlideHolder extends StatefulWidget {
  const SlideHolder({super.key});

  @override
  State<SlideHolder> createState() => _SlideHolderState();
}

class _SlideHolderState extends State<SlideHolder>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  int _previousIndex = -1;

  static const int _slideTransitionDuration = 300;

  late final AnimationController _controller;
  late final Animation<double> _opacity;

  void decrementIndex() {
    if (_index == 0) return;
    setState(() {
      _previousIndex = _index;
      _index = (_index - 1) % slides.length;
    });
  }

  void incrementIndex() {
    if (_index == slides.length - 1) return;
    setState(() {
      _previousIndex = _index;
      _index = (_index + 1) % slides.length;
    });
  }

  void setIndex(int i) => setState(() {
    _index = i;
  });

  bool isRightToLeft() => _previousIndex < _index;

  @override
  void initState() {
    _index = 0;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _slideTransitionDuration),
    );

    _opacity = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: _slideTransitionDuration),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut, // customize the easing
                ),
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: Offset(isRightToLeft() ? 0.15 : -0.15, 0.0),
                        end: const Offset(0.0, 0.0),
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeIn,
                        ),
                      ),
                  child: child,
                ),
              );
            },
            child: IndexedStack(
              key: ValueKey<int>(_index),
              index: _index,
              children: slides,
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              GestureDetector(
                onTap: decrementIndex,
                child: Icon(
                  Icons.chevron_left,
                  key: Key('gesture1'),
                  color: _index == 0
                      ? const Color.fromARGB(150, 158, 158, 158)
                      : const Color.fromARGB(255, 83, 83, 83),
                ),
              ),
              const SizedBox(width: 5),
              Row(
                spacing: 0,
                children: List.generate(
                  slides.length,
                  (i) => GestureDetector(
                    onTap: () => setIndex(i),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsetsGeometry.all(3),
                      child: Transform.scale(
                        scale: 0.4,
                        child: Icon(
                          Icons.fiber_manual_record,
                          key: Key('circle$i'),
                          color: _index == i
                              ? const Color.fromARGB(255, 83, 83, 83)
                              : const Color.fromARGB(150, 158, 158, 158),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              GestureDetector(
                onTap: incrementIndex,
                child: Icon(
                  Icons.chevron_right,
                  key: Key('gesture2'),
                  color: _index == slides.length - 1
                      ? const Color.fromARGB(150, 158, 158, 158)
                      : Color.fromARGB(255, 83, 83, 83),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DecorationColors {
  final Color color;
  final Color border;

  DecorationColors(this.color, this.border);
}

List<DecorationColors> colors = [
  DecorationColors(
    Color.fromARGB(255, 239, 248, 255),
    Color.fromARGB(255, 54, 60, 244),
  ),
  DecorationColors(
    Color.fromARGB(255, 254, 239, 255),
    Color.fromARGB(255, 143, 54, 244),
  ),
  DecorationColors(
    Color.fromARGB(255, 240, 255, 239),
    Color.fromARGB(255, 54, 244, 155),
  ),
  DecorationColors(
    Color.fromARGB(255, 250, 239, 255),
    Color.fromARGB(255, 171, 54, 244),
  ),
  DecorationColors(
    Color.fromARGB(255, 255, 254, 239),
    Color.fromARGB(255, 244, 231, 54),
  ),
  DecorationColors(
    Color.fromARGB(255, 255, 243, 239),
    Color.fromARGB(255, 244, 146, 54),
  ),
];

class Slide extends StatelessWidget {
  Slide(Key? key, this.decorationColors) : super(key: key);
  final DecorationColors decorationColors;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      height: 200,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: decorationColors.color,
        border: Border.all(color: decorationColors.border),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: (key == ValueKey(0))
          ? OverflowBox(maxWidth: 350, maxHeight: 200, child: SlideAnime())
          : SlideOne(),
    );
  }
}

List<Widget> slides = List.generate(
  colors.length,
  (index) => Slide(ValueKey(index), colors[index]),
);

class SlideOne extends StatefulWidget {
  const SlideOne({super.key});

  @override
  State<SlideOne> createState() => _SlideOneState();
}

class _SlideOneState extends State<SlideOne>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _slideX;
  late bool isSecondStage = false;

  @override
  void initState() {
    super.initState();
    isSecondStage = false;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Fade: 0.0 → 1.0
    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Slide: starts 150px to the right, moves to 0
    _slideX = Tween<double>(
      begin: -175.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // print("Animation Finished!");
        Future.delayed(const Duration(milliseconds: 500), () {
          setState(() {
            isSecondStage = true;
          });
        });
      } else if (status == AnimationStatus.dismissed) {
        // Triggers if the animation reverses back to the start
        // print("Animation Back at Start!");
      }
    });

    // Auto-play on start
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentGeometry.topRight,
      children: [
        Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacity.value,
                  child: Transform.translate(
                    offset: Offset(_slideX.value, 0),
                    child: child,
                  ),
                );
              },
              child: ClipRRect(
                // borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'img/home-1.png',
                  width: 165,
                  height: 165,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        if (isSecondStage)
          Align(alignment: AlignmentGeometry.topRight, child: WordAnimation()),
      ],
    );
  }
}

class WordAnimation extends StatelessWidget {
  const WordAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Align(
        alignment: AlignmentGeometry.topLeft,
        child:
            // SizedBox(
            //   width: 150,
            //   child:
            Column(
              // mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              mainAxisAlignment: MainAxisAlignment.start,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Row(
                  spacing: 8.0, // Gap between adjacent words
                  children: [
                    const Text(
                          'Listen',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE8E4FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                    const Text(
                          'To',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: Color(0xFF7B61FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate(delay: 1000.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                  ],
                ),
                Row(
                  spacing: 8.0, // Gap between adjacent words
                  children: [
                    const Text(
                          'Native',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE8E4FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                    const Text(
                          'Speaker',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: Color(0xFF7B61FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate(delay: 1000.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                  ],
                ),
                Row(
                  spacing: 8.0, // Gap between adjacent words
                  children: [
                    const Text(
                          'and',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w300,
                            color: Color(0xFF7B61FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                  ],
                ),
                Row(
                  spacing: 8.0, // Gap between adjacent words
                  children: [
                    const Text(
                          'Repeat',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE8E4FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                    const Text(
                          'After',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: Color(0xFF7B61FF),
                            letterSpacing: -1.5,
                          ),
                        )
                        .animate(delay: 1000.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                  ],
                ),
              ],
            ),
        // ),
      ),
    );
  }
}
