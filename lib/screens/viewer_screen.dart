import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

class ViewerScreen extends StatefulWidget {
  final List<AssetEntity> photos;
  final int initialIndex;

  const ViewerScreen({
    super.key,
    required this.photos,
    required this.initialIndex,
  });

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  late PageController _pageController;
  late int _currentIndex;
  bool _showUI = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);

    // Pantalla completa inmersiva
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Restaurar UI del sistema al salir
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _toggleUI() {
    setState(() => _showUI = !_showUI);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // PageView con las fotos
          GestureDetector(
            onTap: _toggleUI,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.photos.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                return _PhotoPage(asset: widget.photos[index]);
              },
            ),
          ),

          // Barra superior (visible con animación)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            top: _showUI ? 0 : -120,
            left: 0,
            right: 0,
            child: _buildTopBar(),
          ),

          // Indicador inferior
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            bottom: _showUI ? 0 : -80,
            left: 0,
            right: 0,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              Text(
                '${_currentIndex + 1} / ${widget.photos.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == widget.photos.length - 1;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Botón anterior
              AnimatedOpacity(
                opacity: isFirst ? 0.3 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: IconButton(
                  onPressed: isFirst
                      ? null
                      : () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                  icon: const Icon(Icons.chevron_left, color: Colors.white, size: 36),
                ),
              ),

              // Indicador de puntos (máx 5 visibles)
              _buildDotsIndicator(),

              // Botón siguiente
              AnimatedOpacity(
                opacity: isLast ? 0.3 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: IconButton(
                  onPressed: isLast
                      ? null
                      : () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                  icon: const Icon(Icons.chevron_right, color: Colors.white, size: 36),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDotsIndicator() {
    if (widget.photos.length <= 1) return const SizedBox.shrink();

    // Mostrar solo una fracción para galerías grandes
    if (widget.photos.length > 20) {
      return Text(
        '${_currentIndex + 1} de ${widget.photos.length}',
        style: const TextStyle(color: Colors.white54, fontSize: 13),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.photos.length, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == _currentIndex ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == _currentIndex ? Colors.white : Colors.white30,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

/// Widget para cada página del visor
class _PhotoPage extends StatefulWidget {
  final AssetEntity asset;

  const _PhotoPage({required this.asset});

  @override
  State<_PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<_PhotoPage> {
  Uint8List? _imageData;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      // Obtener la imagen en alta calidad para el visor
      final Uint8List? data = await widget.asset.originBytes;
      if (!mounted) return;

      if (data == null) {
        setState(() {
          _error = true;
          _loading = false;
        });
      } else {
        setState(() {
          _imageData = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white54),
          strokeWidth: 2,
        ),
      );
    }

    if (_error || _imageData == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_outlined, color: Colors.white24, size: 64),
            SizedBox(height: 12),
            Text(
              'No se pudo cargar la imagen',
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return InteractiveViewer(
      minScale: 1.0,
      maxScale: 5.0,
      child: Center(
        child: Image.memory(
          _imageData!,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.broken_image_outlined, color: Colors.white24, size: 64),
          ),
        ),
      ),
    );
  }
}