import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:photo_manager/photo_manager.dart';
import '../providers/gallery_provider.dart';
import '../widgets/photo_thumbnail.dart';
import 'viewer_screen.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> with WidgetsBindingObserver {
  bool _cameFromSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GalleryProvider>().loadPhotos();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _cameFromSettings) {
      _cameFromSettings = false;
      final provider = context.read<GalleryProvider>();
      if (provider.state == GalleryState.permissionDenied) {
        provider.retry();
      }
    }
  }

  void _openViewer(BuildContext context, int index) {
    final photos = context.read<GalleryProvider>().photos;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ViewerScreen(photos: photos, initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Galería'),
        actions: [
          Consumer<GalleryProvider>(
            builder: (_, provider, __) {
              if (provider.state == GalleryState.loaded) {
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text('${provider.photos.length}',
                        style: const TextStyle(color: Colors.white54, fontSize: 14)),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<GalleryProvider>(
        builder: (context, provider, _) {
          switch (provider.state) {
            case GalleryState.initial:
            case GalleryState.loading:
              return _buildLoading();
            case GalleryState.permissionDenied:
              return _buildPermissionDenied(provider);
            case GalleryState.empty:
              return _buildEmpty(provider);
            case GalleryState.error:
              return _buildError(provider);
            case GalleryState.loaded:
              return _buildGrid(context, provider);
          }
        },
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
            strokeWidth: 3,
          ),
          SizedBox(height: 20),
          Text('Cargando fotos...', style: TextStyle(color: Colors.white54, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildPermissionDenied(GalleryProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_library_outlined, size: 72, color: Colors.white24),
            const SizedBox(height: 24),
            const Text('Acceso a fotos requerido',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            const Text(
              'Para mostrar tu galería, necesitamos permiso para acceder a tus fotos.',
              style: TextStyle(color: Colors.white54, fontSize: 15, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: provider.retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                _cameFromSettings = true;
                provider.openSettings();
              },
              child: const Text('Abrir Ajustes', style: TextStyle(color: Colors.white38)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(GalleryProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_not_supported_outlined, size: 72, color: Colors.white24),
          const SizedBox(height: 24),
          const Text('No se encontraron fotos',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          const Text('No hay imágenes disponibles en tu dispositivo.',
              style: TextStyle(color: Colors.white54, fontSize: 15)),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: provider.retry,
            icon: const Icon(Icons.refresh, color: Color(0xFF6C63FF)),
            label: const Text('Actualizar', style: TextStyle(color: Color(0xFF6C63FF))),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF6C63FF)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(GalleryProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 72, color: Color(0xFFFF6B6B)),
            const SizedBox(height: 24),
            const Text('Ocurrió un error',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text(provider.errorMessage,
                style: const TextStyle(color: Colors.white38, fontSize: 13),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: provider.retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context, GalleryProvider provider) {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: provider.photos.length,
      itemBuilder: (context, index) {
        return PhotoThumbnail(
          asset: provider.photos[index],
          onTap: () => _openViewer(context, index),
        );
      },
    );
  }
}
