import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

/// @brief 長いテキストを横スクロールさせるマーキーウィジェット
///
/// 画面名: ホーム画面・在庫一覧画面の在庫カード内など
/// 表示領域を超える長い文字列（商品名 / 品種）を自動で往復スクロール表示する
class ScrollingText extends StatefulWidget {
  /// text: 表示する文字列
  final String text;

  /// style: テキストに適用するスタイル
  final TextStyle? style;

  /// @brief ScrollingText のコンストラクタ
  /// @param text 表示文字列
  /// @param key ウィジェットキー
  /// @param style テキストスタイル（任意）
  const ScrollingText(this.text, {super.key, this.style});

  /// @brief 横スクロールテキストの状態管理クラスを生成する
  /// @return 生成された _ScrollingTextState インスタンス
  @override
  State<ScrollingText> createState() => _ScrollingTextState();
}

/// @brief ScrollingText の状態管理クラス
///
/// 文字列幅と描画領域の差分を計測し、必要に応じて往復アニメーションを制御する
class _ScrollingTextState extends State<ScrollingText>
    with SingleTickerProviderStateMixin {
  /// _scrollController: 横スクロール位置を制御するコントローラ
  late final ScrollController _scrollController;

  /// _animation: 往復スクロール用のアニメーションコントローラ
  AnimationController? _animation;

  /// _startTimer: 表示直後の待機後にアニメーションを開始するためのタイマー
  Timer? _startTimer;

  /// _overflowWidth: 表示領域をはみ出す横幅（px）
  double _overflowWidth = 0;

  /// _lastText: 前回計測した文字列（再計算抑制用）
  String _lastText = '';

  /// _lastMaxWidth: 前回計測した最大表示幅（再計算抑制用）
  double _lastMaxWidth = 0;

  /// @brief ウィジェット初期化時にスクロールコントローラを生成する
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  /// @brief 親ウィジェット更新時に表示文字列が変化した場合、計測キャッシュをリセットする
  /// @param oldWidget 更新前の ScrollingText ウィジェット
  @override
  void didUpdateWidget(covariant ScrollingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _lastText = '';
    }
  }

  /// @brief ウィジェット破棄時にアニメーション・タイマー・コントローラを解放する
  @override
  void dispose() {
    _stopAnimation();
    _scrollController.dispose();
    super.dispose();
  }

  /// @brief スクロールアニメーションを開始する（画面表示名が領域を超過する場合のみ呼ばれる）
  void _startAnimation() {
    if (_overflowWidth <= 0 || !mounted) {
      return;
    }
    _animation ??= AnimationController(
      vsync: this,
      duration: Duration(
        // 文字列長に合わせてスクロール速度を一定化する（約70px/秒）
        milliseconds: max((_overflowWidth / 70 * 1000).round(), 1500),
      ),
    )
      ..addListener(() {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_overflowWidth * _animation!.value);
        }
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _animation?.reverse();
        } else if (status == AnimationStatus.dismissed) {
          _animation?.forward();
        }
      });

    if (_animation!.isAnimating) {
      return;
    }
    _startTimer?.cancel();
    // 画面表示直後に激しく動かないよう1秒待機してから開始
    _startTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        _animation?.forward();
      }
    });
  }

  /// @brief アニメーションを停止してスクロール位置を先頭へリセットする
  void _stopAnimation() {
    _startTimer?.cancel();
    _animation?.stop();
    _animation?.dispose();
    _animation = null;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  /// @brief 表示領域とテキスト長から横スクロールの要否を判定する
  /// @param constraints 親ウィジェットから渡されたレイアウト制約
  void _evaluateOverflow(BoxConstraints constraints) {
    if (_lastText == widget.text && _lastMaxWidth == constraints.maxWidth) {
      return;
    }
    _lastText = widget.text;
    _lastMaxWidth = constraints.maxWidth;

    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout(minWidth: 0, maxWidth: double.infinity);

    final overflow = painter.width - constraints.maxWidth;
    if (overflow <= 0) {
      _overflowWidth = 0;
      _stopAnimation();
    } else {
      _overflowWidth = overflow;
      _startAnimation();
    }
  }

  /// @brief 横スクロールテキストウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return LayoutBuilder を用いたクリップ付きスクロールテキストウィジェット
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _evaluateOverflow(constraints);
        });
        return ClipRect(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _scrollController,
            physics: const NeverScrollableScrollPhysics(),
            child: Text(widget.text, style: widget.style),
          ),
        );
      },
    );
  }
}
