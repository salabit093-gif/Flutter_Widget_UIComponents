import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

void main() {
  runApp(MaterialApp(home: RadialExpansionDemo()));
}

class Photo extends StatelessWidget {
  const Photo({
    super.key,
    required this.photo,
    required this.color,
    required this.onTap,
  });

  final String photo;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).primaryColor.withOpacity(0.25),
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints size) {
            return Image.asset(
              photo,
              fit: BoxFit.cover,
            );
          },
        ),
      ),
    );
  }
}

class RadialExpansion extends StatelessWidget {
  const RadialExpansion({
    super.key,
    required this.maxRadius,
    required this.child,
  }) : clipRectSize = 2.0 * (maxRadius / math.sqrt2);

  final double maxRadius;
  final double clipRectSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Center(
        child: SizedBox(
          width: clipRectSize,
          height: clipRectSize,
          child: ClipRect(
            child: child,
          ),
        ),
      ),
    );
  }
}

class RadialExpansionDemo extends StatelessWidget {
  static const double kMinRadius = 32.0;
  static const double kMaxRadius = 128.0;
  static const opacityCurve = Interval(0.0, 0.75, curve: Curves.fastOutSlowIn);

  const RadialExpansionDemo({super.key});

  static Tween<Rect?> _createRectTween(Rect? begin, Rect? end) {
    return MaterialRectCenterArcTween(begin: begin, end: end);
  }

  static Widget _buildPage(
      BuildContext context, String imageName, String description,
      {bool isIcon = false}) {
    return Container(
      color: Theme.of(context).canvasColor,
      child: Center(
        child: Card(
          elevation: 8.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: kMaxRadius * 2.0,
                height: kMaxRadius * 2.0,
                child: Hero(
                  createRectTween: _createRectTween,
                  tag: description,
                  child: RadialExpansion(
                    maxRadius: kMaxRadius,
                    child: isIcon
                        ? Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.book,
                                size: 80, color: Colors.black54),
                          )
                        : Photo(
                            photo: imageName,
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            color: Colors.white,
                          ),
                  ),
                ),
              ),
              Text(
                description,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textScaleFactor: 2.0,
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(
      BuildContext context, String imageName, String description, String program) {
    return Column(
      children: [
        SizedBox(
          width: kMinRadius * 3.0,
          height: kMinRadius * 3.0,
          child: Hero(
            createRectTween: _createRectTween,
            tag: description,
            child: RadialExpansion(
              maxRadius: kMaxRadius,
              child: Photo(
                photo: imageName,
                color: Colors.white,
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder<void>(
                      pageBuilder: (BuildContext context,
                          Animation<double> animation,
                          Animation<double> secondaryAnimation) {
                        return AnimatedBuilder(
                          animation: animation,
                          builder: (BuildContext context, Widget? child) {
                            return Opacity(
                              opacity: opacityCurve.transform(animation.value),
                              child: _buildPage(context, imageName, description),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(description,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(program, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // animation speed
    timeDilation = 4.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GeeksForGeeks'),
        backgroundColor: Colors.green,
      ),
      body: Container(
        padding: const EdgeInsets.all(20.0),
        alignment: FractionalOffset.topCenter,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildHero(context, 'assets/images/anthony.jpg',
                  'Athony Charles Monoy', 'BSIT'),
              const SizedBox(width: 20),
              _buildHero(context, 'assets/images/michael.jpg',
                  'Micheal James Beltran', 'BSIT'),
              const SizedBox(width: 20),
              _buildHero(context, 'assets/images/joshua.jpg',
                  'Joshua Clyde Chavez', 'BSIT'),
              const SizedBox(width: 20),
              _buildHero(context, 'assets/images/blank.png',
                  'Denziel Morales', 'BSIT'),
              const SizedBox(width: 20),
              _buildHero(context, 'assets/images/jennel.jpg',
                  'Jennel Inso', 'BSIT'),
            ],
          ),
        ),
      ),
    );
  }
}
