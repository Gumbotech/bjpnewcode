import 'package:bjpnew/service/session_management_services.dart';
import 'package:bjpnew/service/video_cache_services.dart';
import 'package:bjpnew/service/video_processer_servvice.dart';
import 'package:bjpnew/service/video_processing_services.dart';
import 'package:bjpnew/service/video_thumbnail_service.dart';
import 'package:bjpnew/service/video_generation_service.dart';
import 'package:get_it/get_it.dart';
import 'package:bjpnew/screens/bottombar.dart/bottombarservice.dart';

import 'package:bjpnew/screens/template/templates_viewModel.dart';

import 'package:bjpnew/services/imagesizeservice.dart';
import 'package:bjpnew/services/leaderPhotoservice.dart';
import 'package:bjpnew/services/test.dart';
import 'package:bjpnew/services/textsizeservice.dart';

final locator = GetIt.instance;

void setupLocator() {
  // Register video services in dependency order
  // VideoCacheService must be registered before VideoProcessorService
  locator.registerLazySingleton<VideoCacheService>(() => VideoCacheService());
  locator.registerLazySingleton<VideoProcessingService>(() => VideoProcessingService());
  locator.registerLazySingleton<SessionManagementService>(() => SessionManagementService());
  locator.registerLazySingleton<VideoProcessorService>(() => VideoProcessorService());
  locator.registerLazySingleton<VideoThumbnailService>(() => VideoThumbnailService());
  locator.registerLazySingleton(() => VideoGenerationService());
  locator.registerLazySingleton(() => UserService());

  locator.registerLazySingleton<ImageSizeService>(() => ImageSizeService());
  locator.registerFactory<TemplatesViewModel>(() => TemplatesViewModel());

  locator.registerLazySingleton(() => TextSizeService());

  locator.registerLazySingleton(() => ImageService());

  locator.registerLazySingleton(() => BottomBarService());
}
