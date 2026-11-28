import 'package:flutter/material.dart';

/// Standard screen layout: app bar, safe area and optional padding.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.padding = EdgeInsets.zero,
    this.showAppBar = true,
    this.resizeToAvoidBottomInset = true,
  });

  final String? title;

  /// Replaces [title] with a custom widget.
  final Widget? titleWidget;
  final Widget body;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final bool showAppBar;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: showAppBar
          ? AppBar(
              leading: leading,
              title: titleWidget ?? (title == null ? null : Text(title!)),
              actions: actions,
            )
          : null,
      body: SafeArea(
        top: !showAppBar,
        child: Padding(padding: padding, child: body),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
