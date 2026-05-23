import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdHelper {
  // ユニットIDの設定 (テスト用IDを入れています。本番は strings.xml に相当する定数から取得してください)
  static String get bannerAdUnitId {
    if (kIsWeb) {
      return ''; // Web用のID（もしあれば）
    }
    // ここで defaultTargetPlatform を使うと Web でもエラーになりません
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'ca-app-pub-3758764551932790/1293893886';
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    throw UnsupportedError("Unsupported platform");
  }

  static Future<BannerAd?> loadAdaptiveBannerAd({
    required BuildContext context,
    required Function(BannerAd) onAdLoaded,
    required Function(LoadAdError) onAdFailed,
  }) async {
    // 【重要】Webの場合は広告をロードせずに終了する
    if (kIsWeb) {
      developer.log('Ads are not supported on Web.', name: 'AdHelper');
      return null;
    }

    final AnchoredAdaptiveBannerAdSize? size =
    await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      MediaQuery.of(context).size.width.truncate(),
    );

    if (size == null) return null;

    final bannerAd = BannerAd(
      size: size,
      adUnitId: bannerAdUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          developer.log('Ad loaded successfully.', name: 'AdHelper');
          onAdLoaded(ad as BannerAd);
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          developer.log(
            'Ad failed to load: ${error.message}',
            name: 'AdHelper',
            error: error,
          );
          ad.dispose();
          onAdFailed(error);
        },
      ),
    );

    await bannerAd.load();
    return bannerAd;
  }

  /// Java版の getAdSize 相当：画面幅からアダプティブバナーのサイズを計算する
  static Future<AnchoredAdaptiveBannerAdSize?> getAdaptiveSize(BuildContext context) async {
    // 画面幅（dp）を取得
    final double width = MediaQuery.of(context).size.width;

    // SDKにサイズを計算させる
    return await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width.truncate());
  }
}