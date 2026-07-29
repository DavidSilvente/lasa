import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../application/card_share_coordinator.dart';
import '../data/demo_session_catalog.dart';
import 'reading_achievement_card.dart';

/// Reading card screen: previews the first demo session and offers a share
/// action that exports the card as a PNG through the native share sheet.
class ReadingCardScreen extends StatefulWidget {
  const ReadingCardScreen({super.key});

  @override
  State<ReadingCardScreen> createState() => _ReadingCardScreenState();
}

class _ReadingCardScreenState extends State<ReadingCardScreen> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isSharing = false;

  @override
  Widget build(BuildContext context) {
    final catalog = Provider.of<DemoSessionCatalog>(context);
    final session = catalog.first;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: ReadingAchievementCard(
                        boundaryKey: _boundaryKey,
                        session: session,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Builder(
                    builder: (buttonContext) {
                      return Tooltip(
                        message: 'Compartir',
                        child: FilledButton.icon(
                          onPressed: _isSharing
                              ? null
                              : () => _onShare(buttonContext),
                          icon: _isSharing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Icon(Icons.share),
                          label: Text(
                            _isSharing ? 'Compartiendo...' : 'Compartir',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _onShare(BuildContext buttonContext) async {
    final coordinator = Provider.of<CardShareCoordinator>(
      buttonContext,
      listen: false,
    );
    final origin = _sharePositionOrigin(buttonContext);

    setState(() => _isSharing = true);
    try {
      await coordinator.share(_boundaryKey, origin);
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo compartir: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Rect _sharePositionOrigin(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    if (box == null) return Rect.zero;
    final topLeft = box.localToGlobal(Offset.zero);
    return topLeft & box.size;
  }
}
