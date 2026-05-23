import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../helpers/ad_helper.dart';

class MyAdBanner extends StatefulWidget {
  const MyAdBanner({super.key});

  @override
  State<MyAdBanner> createState() => _MyAdBannerState();
}

class _MyAdBannerState extends State<MyAdBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  double? _adHeight; // 計算された高さを保持する変数

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // すでにロード中・ロード済みの場合は何もしない
    if (_bannerAd == null) {
      _loadAd();
    }
  }

  void _loadAd() async {
    // 1. ロード前にサイズだけを先に計算する (Java版の getAdSize 相当)
    final size = await AdHelper.getAdaptiveSize(context);
    if (size == null) return;

    // この時点で高さをセットして setState し、枠を確保する
    setState(() {
      _adHeight = size.height.toDouble();
    });

    // 2. 実際の広告オブジェクトを作成
    _bannerAd = BannerAd(
      size: size,
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          // 失敗した場合は枠を消すために高さを0にする (Java版の VISIBILITY = GONE 相当)
          setState(() {
            _isLoaded = false;
            _adHeight = 0;
          });
        },
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    // 高さがまだ計算できていない時は何も出さない
    if (_adHeight == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      height: _adHeight, // 広告がロードされる前からこの高さを維持する！
      alignment: Alignment.center,
      child: _isLoaded && _bannerAd != null
          ? AdWidget(ad: _bannerAd!) // ロード完了したら表示
          : const SizedBox.shrink(), // ロード中は空白だが、高さ (_adHeight) は Container が保持
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }
}