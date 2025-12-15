import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

/// A generic, reusable searchable dropdown widget that supports both local and remote (API-based) search.
class AppSearchDropdownMenu<T> extends StatefulWidget {
  const AppSearchDropdownMenu({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    required this.labelExtractor,
    required this.title,
    this.hintText,
    this.prefixIcon,
    this.isMandatory = false,
    this.onCancel,
    this.onFocusChanged,
    this.parentScrollController,
    this.searchApi,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.isError = false,
    this.iconExtractor,
    this.validator,
    this.showSelectedIcon = false,
    this.labelStyle,
    this.textStyle,
    this.bottomPadding = 100,
    this.bottomSpace = 10,
    this.onErrorChanged,
    this.onEditingComplete,
    this.controller,
  });

  final List<T> items;
  final T? selectedValue;
  final ValueChanged<T?> onChanged;
  final String Function(T item) labelExtractor;
  final String title;
  final String? hintText;
  final PhosphorIconData? prefixIcon;
  final bool isMandatory;
  final VoidCallback? onCancel;
  final Function(bool b)? onFocusChanged;
  final ScrollController? parentScrollController;
  final Future<List<T>> Function(String)? searchApi;
  final Duration debounceDuration;
  final Widget? Function(T item)? iconExtractor;
  final String? Function(String?)? validator;
  final bool showSelectedIcon;
  final TextStyle? labelStyle;
  final TextStyle? textStyle;
  final bool isError;
  final ValueChanged<bool>? onErrorChanged;
  final double bottomPadding;
  final double bottomSpace;
  final VoidCallback? onEditingComplete;
  final TextEditingController? controller;

  @override
  State<AppSearchDropdownMenu<T>> createState() => _AppSearchDropdownMenuState<T>();
}

class _AppSearchDropdownMenuState<T> extends State<AppSearchDropdownMenu<T>> {
  final LayerLink _layerLink = LayerLink();
  late final TextEditingController _searchController;
  final scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  bool _isLoading = false;
  List<T> _filteredItems = [];
  Timer? _debounce;
  String _initialText = '';
  bool _hasUserModifiedText = false;
  bool _internalIsError = false;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    _searchController = widget.controller ?? TextEditingController();
    _ownsController = widget.controller == null;

    _filteredItems = widget.items;
    _internalIsError = widget.isError;

    if (widget.selectedValue != null) {
      _initialText = widget.labelExtractor(widget.selectedValue as T);
      _searchController.text = _initialText;
    }

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _showOverlay();
        widget.onFocusChanged?.call(true);
        handleDropdownFocus(true);
      } else {
        widget.onFocusChanged?.call(false);
      }
    });

    _searchController.addListener(_onSearchChanged);
  }

  void _updateErrorState(bool hasError) {
    if (_internalIsError != hasError) {
      setState(() {
        _internalIsError = hasError;
      });
      widget.onErrorChanged?.call(hasError);
    }
  }

  bool get _currentIsError => widget.isError || _internalIsError;

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query != _initialText) {
      _hasUserModifiedText = true;
    }

    _debounce?.cancel();
    _debounce = Timer(widget.debounceDuration, () async {
      if (!mounted) return;

      if (_hasUserModifiedText && query.length >= 3 && widget.searchApi != null) {
        if (mounted) {
          setState(() => _isLoading = true);
        }

        _overlayEntry?.markNeedsBuild();

        try {
          final results = await widget.searchApi!(query);

          if (!mounted) return;

          setState(() {
            _filteredItems = results;
            _isLoading = false;
          });
          _updateErrorState(_filteredItems.isEmpty);
          _overlayEntry?.markNeedsBuild();
        } catch (e) {
          if (!mounted) return;

          setState(() {
            _isLoading = false;
            _filteredItems = [];
          });
          _overlayEntry?.markNeedsBuild();
        }
      } else {
        if (!mounted) return;

        setState(() {
          _filteredItems = widget.items;
          _isLoading = false;
        });
        _overlayEntry?.markNeedsBuild();
      }
    });
  }

  void handleDropdownFocus(bool hasFocus) {
    if (widget.parentScrollController != null && hasFocus) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (widget.parentScrollController!.hasClients) {
          final currentOffset = widget.parentScrollController!.offset;
          final maxOffset = widget.parentScrollController!.position.maxScrollExtent;
          final targetOffset = math.min(currentOffset + 300, maxOffset + 300);
          widget.parentScrollController!.animateTo(
            targetOffset,
            duration: const Duration(milliseconds: 800),
            curve: Curves.ease,
          );
        }
      });
    }
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Overlay barrier: tap outside to close
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _removeOverlay();
                  _focusNode.unfocus();
                },
                child: const SizedBox(),
              ),
            ),

            _createOverlayPositioned(),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _createOverlayPositioned() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return Positioned(
      left: offset.dx,
      top: offset.dy + size.height + widget.bottomSpace,
      width: size.width,
      child: CompositedTransformFollower(
        link: _layerLink,
        offset: Offset(0, size.height + widget.bottomSpace),
        showWhenUnlinked: false,
        child: Material(
          elevation: 1,
          borderRadius: BorderRadius.circular(8),
          color: AppState.appColor.surfaceLight,
          child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 300), child: _buildOverlayContent()),
        ),
      ),
    );
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: AppState.appColor.strokeAlternate, width: 1),
  );

  BoxDecoration get boxDecoration => BoxDecoration(
    color: AppState.appColor.surfaceLight,
    border: Border.all(color: AppState.appColor.strokeAlternate),
    borderRadius: BorderRadius.circular(8),
  );

  Widget _buildOverlayContent() {
    if (_isLoading) {
      return DecoratedBox(
        decoration: boxDecoration,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppState.appColor.primary, strokeWidth: 2),
              AppSpacing.h8,
              Text(
                'Searching...',
                style: AppState.appTextStyle.body3Medium.copyWith(color: AppState.appColor.textTertiary),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredItems.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: boxDecoration,
      child: Scrollbar(
        controller: scrollController,
        radius: const Radius.circular(8),
        thickness: 6,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _filteredItems.length,
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            final item = _filteredItems[index];
            return ListTile(
              onTap: () {
                widget.onChanged(item);
                _updateErrorState(false);
                final newText = widget.labelExtractor(item);
                _searchController.text = newText;
                _initialText = newText;
                _hasUserModifiedText = false;
                _focusNode.unfocus();
              },
              title: Text(widget.labelExtractor(item), style: AppState.appTextStyle.body2Medium),
              leading: widget.iconExtractor != null
                  ? SizedBox(width: 20, height: 20, child: widget.iconExtractor!(item) ?? AppSpacing.zero)
                  : null,
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    if (_ownsController) _searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title.isNotEmpty) ...[
            widget.labelStyle != null
                ? RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(text: widget.title, style: widget.labelStyle),
                        if (widget.isMandatory)
                          TextSpan(
                            text: ' *',
                            style: AppState.appTextStyle.body3Medium.copyWith(color: AppState.appColor.errorBase),
                          ),
                      ],
                    ),
                  )
                : MandatoryText(isMandatory: widget.isMandatory, title: widget.title),
            AppSpacing.h8,
          ],
          TextFormField(
            controller: _searchController,
            focusNode: _focusNode,
            validator: widget.validator,
            onEditingComplete: () {
              SystemChannels.textInput.invokeMethod('TextInput.hide');
              _showOverlay();
              widget.onEditingComplete?.call();
            },
            textInputAction: TextInputAction.done,
            style:
                widget.textStyle ?? AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textPrimary),
            decoration: InputDecoration(
              hintText: widget.hintText ?? "Search",
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : ImageView(
                      imageData: ImageData(type: ImageType.icon, iconData: widget.prefixIcon),
                      color: AppState.appColor.iconPrimary,
                    ),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        _initialText = '';
                        _hasUserModifiedText = false;
                        widget.onCancel?.call();
                        setState(() {
                          _filteredItems = widget.items;
                          _isLoading = false;
                        });
                        _overlayEntry?.markNeedsBuild();
                      },
                      child: ImageView(
                        imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.x),
                        width: 20,
                        height: 20,
                        color: AppState.appColor.iconPrimary,
                      ),
                    ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              filled: true,
              hintStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textTertiary),
              fillColor: AppState.appColor.surfaceLight,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(
                  color: widget.isError && _currentIsError
                      ? AppState.appColor.errorBase
                      : AppState.appColor.strokeAlternate,
                  width: 2,
                ),
              ),
              border: border.copyWith(
                borderSide: BorderSide(
                  color: widget.isError && _currentIsError
                      ? AppState.appColor.errorBase
                      : AppState.appColor.strokeAlternate,
                ),
              ),
              enabledBorder: border.copyWith(
                borderSide: BorderSide(
                  color: widget.isError && _currentIsError
                      ? AppState.appColor.errorBase
                      : AppState.appColor.strokeAlternate,
                ),
              ),
            ),
          ),
          AppSpacing.h16,
        ],
      ),
    );
  }
}
