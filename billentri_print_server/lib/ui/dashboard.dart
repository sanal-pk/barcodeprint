import 'dart:io';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:window_manager/window_manager.dart';
import 'package:url_launcher/url_launcher.dart';
import '../server/print_server.dart';

class DashboardScreen extends StatefulWidget {
  final int port;
  final String localIp;

  const DashboardScreen({super.key, required this.port, required this.localIp});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  PrinterProfile _selectedProfile = PrinterProfile.tscTtp244Pro2Up;
  bool _isExpanded = false;
  late final AnimationController _blinkController;

  static const Size _collapsedSize = Size(240, 48);
  static const Size _expandedSize = Size(340, 400);

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  Future<void> _toggleExpanded(bool expand) async {
    setState(() => _isExpanded = expand);
    final targetSize = expand ? _expandedSize : _collapsedSize;
    await windowManager.setSize(targetSize);
    await windowManager.setResizable(false);
    await windowManager.setAlignment(Alignment.bottomRight);
  }

  Widget _buildCollapsedPill() {
    const brandColor = Color(0xFF016F42);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DragToMoveArea(
        child: GestureDetector(
          onTap: () => _toggleExpanded(true),
          child: Container(
            width: _collapsedSize.width,
            height: _collapsedSize.height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: brandColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeTransition(
                  opacity: Tween<double>(begin: 0.25, end: 1.0)
                      .animate(_blinkController),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4ADE80),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Billentri - Barcode',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isExpanded) {
      return _buildCollapsedPill();
    }

    final localIp = widget.localIp;
    final port = widget.port;
    final serverUrl = 'http://$localIp:$port';
    const brandColor = Color(0xFF016F42);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DragToMoveArea(
        child: Container(
          width: _expandedSize.width,
          height: _expandedSize.height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              // Compact Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: const BoxDecoration(
                  color: brandColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    FadeTransition(
                      opacity: Tween<double>(begin: 0.25, end: 1.0)
                          .animate(_blinkController),
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4ADE80),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Billentri - Barcode',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _toggleExpanded(false),
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              // Compact Body: Small QR + Test Barcode + Check Server
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: QrImageView(
                              data: serverUrl,
                              version: QrVersions.auto,
                              size: 130.0,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: brandColor,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: brandColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            serverUrl,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              final payload = {
                                'profile': _selectedProfile.id,
                                'items': [
                                  {
                                    "companyName": "BillEntri",
                                    "itemName": "Apple",
                                    "barcode": "108011520",
                                    "price": 100.00,
                                    "currency": "Rs.",
                                    "marginLeft": 15,
                                    "marginTop": 15,
                                    "rowGap": 3,
                                    "columnGap": 0
                                  },
                                  {
                                    "companyName": "BillEntri",
                                    "itemName": "Orange",
                                    "barcode": "115545420",
                                    "price": 180.00,
                                    "currency": "Rs.",
                                    "marginLeft": 15,
                                    "marginTop": 15,
                                    "rowGap": 3,
                                    "columnGap": 0
                                  }
                                ],
                              };

                              try {
                                final client = HttpClient();
                                final request = await client.postUrl(
                                  Uri.parse('http://$localIp:$port/print-bulk'),
                                );
                                request.headers.set('content-type', 'application/json');
                                request.write(jsonEncode(payload));
                                final response = await request.close();
                                if (response.statusCode == 200 && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Test print sent successfully!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Test print failed: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.print, size: 18),
                            label: const Text('Test Barcode'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => launchUrl(Uri.parse(serverUrl)),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Check Server'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: brandColor,
                              side: const BorderSide(color: brandColor),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(
    int number,
    String boldText,
    String normalText, {
    String? highlightText,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFF016F42),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Color(0xFF4B5563),
                fontSize: 15,
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: '$boldText ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (highlightText != null) ...[
                  TextSpan(text: normalText.split(highlightText)[0]),
                  WidgetSpan(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        highlightText,
                        style: const TextStyle(
                          color: Color(0xFF016F42),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          fontSize: 13,
                        ),
                      ),
                    ),
                    alignment: PlaceholderAlignment.middle,
                  ),
                  TextSpan(text: normalText.split(highlightText)[1]),
                ] else
                  TextSpan(text: normalText),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
