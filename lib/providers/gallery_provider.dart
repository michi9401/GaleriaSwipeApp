import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

enum GalleryState { initial, loading, loaded, empty, error, permissionDenied }

class GalleryProvider extends ChangeNotifier {
  GalleryState _state = GalleryState.initial;
  List<AssetEntity> _photos = [];
  String _errorMessage = '';
  bool _isLoading = false; // Guard para evitar llamadas simultáneas

  GalleryState get state => _state;
  List<AssetEntity> get photos => _photos;
  String get errorMessage => _errorMessage;

  Future<void> loadPhotos() async {
    // Evitar llamadas simultáneas
    if (_isLoading) return;
    _isLoading = true;

    _state = GalleryState.loading;
    notifyListeners();

    try {
      // Solicitar permisos usando permission_handler directamente
      final PermissionStatus status = await Permission.photos.request();

      // En Android < 13 usar storage
      PermissionStatus storageStatus = PermissionStatus.denied;
      if (!status.isGranted) {
        storageStatus = await Permission.storage.request();
      }

      final bool hasPermission = status.isGranted || 
                                  status.isLimited || 
                                  storageStatus.isGranted;

      if (!hasPermission) {
        _state = GalleryState.permissionDenied;
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Obtener álbumes con imágenes
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        filterOption: FilterOptionGroup(
          imageOption: const FilterOption(
            sizeConstraint: SizeConstraint(minWidth: 100, minHeight: 100),
          ),
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );

      if (albums.isEmpty) {
        _photos = [];
        _state = GalleryState.empty;
        notifyListeners();
        return;
      }

      // Obtener fotos del álbum "recientes" (primer álbum = todos)
      final AssetPathEntity recentAlbum = albums.first;
      final int count = await recentAlbum.assetCountAsync;

      if (count == 0) {
        _photos = [];
        _state = GalleryState.empty;
        notifyListeners();
        return;
      }

      // Cargar hasta 500 fotos
      final List<AssetEntity> assets = await recentAlbum.getAssetListRange(
        start: 0,
        end: count > 500 ? 500 : count,
      );

      _photos = assets;
      _state = GalleryState.loaded;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = GalleryState.error;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    _isLoading = false; // Reset guard al reintentar manualmente
    await loadPhotos();
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}