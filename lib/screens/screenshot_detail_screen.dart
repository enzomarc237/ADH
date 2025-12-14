import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:provider/provider.dart';
import '../models/screenshot.dart';
import '../models/design_specification.dart';
import '../providers/screenshot_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cached_screenshot_image.dart';

class ScreenshotDetailScreen extends StatefulWidget {
  final String screenshotId;

  const ScreenshotDetailScreen({super.key, required this.screenshotId});

  @override
  State<ScreenshotDetailScreen> createState() => _ScreenshotDetailScreenState();
}

class _ScreenshotDetailScreenState extends State<ScreenshotDetailScreen> {
  Screenshot? _screenshot;
  DesignSpecification? _designSpec;
  bool _isLoading = true;
  bool _isAnalyzing = false;
  final TransformationController _transformationController = TransformationController();
  double _currentZoom = 1.0;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _onInteractionUpdate(ScaleUpdateDetails details) {
    setState(() {
      _currentZoom = _transformationController.value.getMaxScaleOnAxis();
    });
  }

  void _zoomIn() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale * 1.2).clamp(0.5, 5.0);
    _setZoom(newScale);
  }

  void _zoomOut() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale / 1.2).clamp(0.5, 5.0);
    _setZoom(newScale);
  }

  void _resetZoom() {
    _setZoom(1.0);
  }

  void _setZoom(double scale) {
    _transformationController.value = Matrix4.diagonal3Values(scale, scale, 1.0);

    setState(() {
      _currentZoom = scale;
    });
  }

  Future<void> _loadData() async {
    final provider = context.read<ScreenshotProvider>();
    final screenshot = await provider.getScreenshotById(widget.screenshotId);
    final designSpec =
        await provider.getDesignSpecification(widget.screenshotId);

    debugPrint('Loaded screenshot: ${screenshot?.id}');
    debugPrint('Loaded design spec: ${designSpec?.id}');
    if (designSpec != null) {
      debugPrint('Design spec has ${designSpec.colorPalette.length} colors');
      debugPrint(
          'Design spec has ${designSpec.uiComponents.length} components');
      debugPrint(
          'Design spec has ${designSpec.typography.length} typography items');
    }

    setState(() {
      _screenshot = screenshot;
      _designSpec = designSpec;
      _isLoading = false;
    });
  }

  Future<void> _runAnalysis() async {
    if (_screenshot == null) return;

    setState(() => _isAnalyzing = true);

    try {
      final provider = context.read<ScreenshotProvider>();
      await provider
          .analyzeScreenshot(widget.screenshotId); // This triggers LLM analysis

      // Reload data to show new design specs
      await _loadData();

      if (mounted) {
        showMacosAlertDialog(
          context: context,
          builder: (context) => MacosAlertDialog(
            appIcon: const MacosIcon(CupertinoIcons.checkmark_circle),
            title: const Text('Analysis Complete'),
            message: const Text(
                'AI analysis has been completed for this screenshot.'),
            primaryButton: PushButton(
              controlSize: ControlSize.large,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showMacosAlertDialog(
          context: context,
          builder: (context) => MacosAlertDialog(
            appIcon: const MacosIcon(CupertinoIcons.exclamationmark_triangle),
            title: const Text('Analysis Failed'),
            message: Text('Failed to analyze screenshot: $e'),
            primaryButton: PushButton(
              controlSize: ControlSize.large,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MacosWindow(
      sidebar: Sidebar(
        minWidth: 280,
        decoration: BoxDecoration(
          color: AppTheme.of(context).backgroundSidebar,
        ),
        builder: (context, scrollController) {
          return SidebarItems(
            currentIndex: 0,
            onChanged: (_) {},
            items: const [
              SidebarItem(
                leading: MacosIcon(CupertinoIcons.photo),
                label: Text('Screenshot'),
              ),
            ],
          );
        },
        bottom: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_designSpec != null) ...[
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.of(context).success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Analysis Complete',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.of(context).textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${_designSpec!.colorPalette.length} colors, ${_designSpec!.uiComponents.length} components',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.of(context).textSecondary,
                  ),
                ),
              ] else if (_isAnalyzing) ...[
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.of(context).info,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Analyzing...',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.of(context).textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'AI processing in progress',
                  style: AppTheme.bodySmall(context).copyWith(
                    color: AppTheme.of(context).textSecondary,
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.of(context).primaryOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ready to Analyze',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.of(context).textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Click Analyze button',
                  style: AppTheme.bodySmall(context).copyWith(
                    color: AppTheme.of(context).textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      endSidebar: Sidebar(
        minWidth: 380,
        maxWidth: 480,
        decoration: BoxDecoration(
          color: AppTheme.of(context).backgroundSidebar,
        ),
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const MacosIcon(
                      CupertinoIcons.wand_stars,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI Analysis',
                      style: AppTheme.headingSmall(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  _buildAnalysisProgressSection(),
                ] else if (_designSpec != null) ...[
                  _buildDesignSpecsSidebar(),
                ] else ...[
                  _buildNoAnalysisSection(),
                ],
              ],
            ),
          );
        },
      ),
      child: MacosScaffold(
        backgroundColor: AppTheme.of(context).backgroundLight,
        toolBar: ToolBar(
          leading: MacosBackButton(
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(_screenshot?.title ?? 'Screenshot Details'),
          actions: [
            if (!_isLoading && _screenshot != null)
              ToolBarIconButton(
                label: 'Analyze',
                icon: const MacosIcon(CupertinoIcons.wand_stars),
                onPressed: _isAnalyzing ? null : _runAnalysis,
                showLabel: true,
              ),
          ],
        ),
        children: [
          ContentArea(
            builder: (context, scrollController) {
              if (_isLoading) {
                return const Center(child: ProgressCircle());
              }

              if (_screenshot == null) {
                return Center(
                    child: Text('Screenshot not found',
                        style: AppTheme.bodyMedium(context)));
              }

              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageSection(),
                    const SizedBox(height: 24),
                    _buildMetadataSection(),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      children: [
        // Zoom Controls
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PushButton(
                controlSize: ControlSize.small,
                onPressed: _zoomOut,
                child: const MacosIcon(CupertinoIcons.minus),
              ),
              const SizedBox(width: 8),
              Text(
                '${(_currentZoom * 100).round()}%',
                style: AppTheme.bodySmall(context),
              ),
              const SizedBox(width: 8),
              PushButton(
                controlSize: ControlSize.small,
                onPressed: _zoomIn,
                child: const MacosIcon(CupertinoIcons.plus),
              ),
              const SizedBox(width: 16),
              PushButton(
                controlSize: ControlSize.small,
                onPressed: _resetZoom,
                child: const Text('Reset'),
              ),
            ],
          ),
        ),
        // Image Viewer
        Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
            minHeight: 200,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.of(context).borderLight),
            borderRadius: BorderRadius.circular(8),
            color: AppTheme.of(context).backgroundLight,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: InteractiveViewer(
              transformationController: _transformationController,
              minScale: 0.5,
              maxScale: 5.0,
              onInteractionUpdate: _onInteractionUpdate,
              child: CachedScreenshotImage(
                imagePath: _screenshot!.imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Metadata',
          style: AppTheme.headingMedium(context),
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Title', _screenshot!.title ?? 'Untitled'),
        _buildInfoRow(
            'Description', _screenshot!.description ?? 'No description'),
        _buildInfoRow('Created', _screenshot!.creationDate.toString()),
        _buildInfoRow('Uploaded', _screenshot!.uploadTimestamp.toString()),
        if (_screenshot!.sourceUrl != null)
          _buildInfoRow('Source', _screenshot!.sourceUrl!),
        if (_screenshot!.tags.isNotEmpty)
          _buildInfoRow('Tags', _screenshot!.tags.join(', ')),
        if (_screenshot!.categories.isNotEmpty)
          _buildInfoRow('Categories', _screenshot!.categories.join(', ')),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.of(context).textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(value,
                style: AppTheme.bodyMedium(context)
                    .copyWith(color: AppTheme.of(context).textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisProgressSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.of(context).backgroundSidebar.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: Column(
        children: [
          const ProgressCircle(),
          const SizedBox(height: 16),
          Text(
            'Analyzing screenshot with AI...',
            style: AppTheme.headingSmall(context),
          ),
          const SizedBox(height: 8),
          Text(
            'This may take a few moments',
            style: AppTheme.bodySmall(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDesignSpecsSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Color Palette
        _buildSidebarSection(
          title: 'Color Palette',
          icon: CupertinoIcons.circle_fill,
          content: _designSpec!.colorPalette.isNotEmpty
              ? Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _designSpec!.colorPalette.map((color) {
                    return _buildColorChip(color);
                  }).toList(),
                )
              : Text(
                  'No colors detected',
                  style: AppTheme.bodySmall(context),
                ),
        ),

        const SizedBox(height: 20),

        // UI Components
        _buildSidebarSection(
          title: 'UI Components',
          icon: CupertinoIcons.rectangle_fill_on_rectangle_fill,
          content: _designSpec!.uiComponents.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_designSpec!.uiComponents.length} components detected',
                      style: AppTheme.bodySmall(context),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _designSpec!.uiComponents.length,
                        itemBuilder: (context, index) {
                          final component = _designSpec!.uiComponents[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.of(context)
                                  .backgroundSidebar
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  component.type,
                                  style: AppTheme.labelMedium(context),
                                ),
                                if (component.label != null) ...[
                                  Text(
                                    component.label!,
                                    style: AppTheme.bodySmall(context)
                                        .copyWith(fontSize: 10),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Text(
                  'No components detected',
                  style: AppTheme.bodySmall(context),
                ),
        ),

        const SizedBox(height: 20),

        // Typography
        _buildSidebarSection(
          title: 'Typography',
          icon: CupertinoIcons.textformat,
          content: _designSpec!.typography.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_designSpec!.typography.length} styles detected',
                      style: AppTheme.bodySmall(context),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _designSpec!.typography.length,
                        itemBuilder: (context, index) {
                          final typography = _designSpec!.typography[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.of(context)
                                  .backgroundSidebar
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (typography.fontFamily != null)
                                  Text(
                                    typography.fontFamily!,
                                    style: AppTheme.labelMedium(context)
                                        .copyWith(fontSize: 10),
                                  ),
                                if (typography.fontSizePx != null)
                                  Text(
                                    '${typography.fontSizePx}px',
                                    style: AppTheme.bodySmall(context)
                                        .copyWith(fontSize: 9),
                                  ),
                                if (typography.fontWeight != null)
                                  Text(
                                    typography.fontWeight!,
                                    style: AppTheme.bodySmall(context)
                                        .copyWith(fontSize: 9),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Text(
                  'No typography detected',
                  style: AppTheme.bodySmall(context),
                ),
        ),

        const SizedBox(height: 20),

        // Design Insights
        if (_designSpec!.generalDesignInfo != null &&
            _designSpec!.generalDesignInfo!.isNotEmpty) ...[
          _buildSidebarSection(
            title: 'Design Insights',
            icon: CupertinoIcons.lightbulb,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_designSpec!.generalDesignInfo!['llm_design_style'] != null)
                  _buildInsightItem('Style',
                      _designSpec!.generalDesignInfo!['llm_design_style']),
                if (_designSpec!.generalDesignInfo!['llm_color_scheme'] != null)
                  _buildInsightItem('Colors',
                      _designSpec!.generalDesignInfo!['llm_color_scheme']),
                if (_designSpec!.generalDesignInfo!['llm_layout_approach'] !=
                    null)
                  _buildInsightItem('Layout',
                      _designSpec!.generalDesignInfo!['llm_layout_approach']),
                if (_designSpec!.generalDesignInfo!['llm_design_system'] !=
                    null)
                  _buildInsightItem('Design System',
                      _designSpec!.generalDesignInfo!['llm_design_system']),
                if (_designSpec!.generalDesignInfo!['llm_design_patterns'] !=
                    null)
                  _buildInsightItem('Patterns',
                      _designSpec!.generalDesignInfo!['llm_design_patterns']),
                if (_designSpec!
                        .generalDesignInfo!['llm_accessibility_analysis'] !=
                    null)
                  _buildInsightItem(
                      'Accessibility',
                      _designSpec!
                          .generalDesignInfo!['llm_accessibility_analysis']),
                if (_designSpec!.generalDesignInfo!['llm_insights'] !=
                    null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Key Insights:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.of(context).textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...(_designSpec!.generalDesignInfo!['llm_insights'] as List)
                      .map(
                    (insight) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '• $insight',
                        style:
                            AppTheme.bodySmall(context).copyWith(fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        Text(
          'Analyzed: ${_designSpec!.analysisTimestamp.toLocal().toString().split('.')[0]}',
          style: AppTheme.bodySmall(context).copyWith(fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildSidebarSection({
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MacosIcon(icon, size: 14),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.of(context).textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        content,
      ],
    );
  }

  Widget _buildInsightItem(String label, dynamic value) {
    String displayValue;

    if (value is List) {
      displayValue = value.join(', ');
    } else if (value is Map) {
      displayValue = value.toString();
    } else {
      displayValue = value?.toString() ?? '';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.of(context).textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            displayValue,
            style: AppTheme.bodySmall(context).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildNoAnalysisSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.of(context).backgroundSidebar.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
           const MacosIcon(
             CupertinoIcons.wand_stars,
             size: 32,
           ),
           const SizedBox(height: 12),
           const Text(
             'No AI Analysis Yet',
             style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
           ),
           const SizedBox(height: 8),
          Text(
            'Click the "Analyze" button in the toolbar to run AI-powered analysis on this screenshot.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.of(context).textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorChip(ColorInfo color) {
    final colorValue = _parseHexColor(color.hex);
    return Tooltip(
      message:
          'Click to copy: ${color.hex}${color.role != null ? " (${color.role})" : ""}',
      child: GestureDetector(
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: color.hex));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Copied ${color.hex} to clipboard'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: colorValue,
            borderRadius: BorderRadius.circular(8),
            border:
                Border.all(color: AppTheme.of(context).borderLight, width: 2),
          ),
          child: Center(
            child: Text(
              color.hex,
              style: TextStyle(
                fontSize: 9,
                color: _getContrastColor(colorValue),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _parseHexColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  Color _getContrastColor(Color color) {
    final luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;
    return luminance > 0.5 ? CupertinoColors.black : CupertinoColors.white;
  }
}
