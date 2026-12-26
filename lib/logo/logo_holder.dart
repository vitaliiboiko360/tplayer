import 'package:material_ui/material_ui.dart';
import 'package:tplayer/logo/long_shadow_text_effect.dart';

class LogoHolder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      width: 360,
      child: Stack(
        fit: StackFit.loose,
        children: [
          Image.asset('img/logo.png', width: 120, height: 120),
          Positioned(
            left: 80,
            top: 55,
            child: SizedBox(
              width: 250,
              height: 60,
              child: FittedBox(
                fit: BoxFit.scaleDown, // Scales down only if it exceeds the box
                child: LongShadowText(text: 'Language Shadowing'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//, width: 120, height: 120
