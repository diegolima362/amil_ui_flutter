import 'dart:math' show max, min;

import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart'
    show NavigationBar, NavigationDestination, Theme;
import 'package:naked_ui/naked_ui.dart';

import '../adaptive_size.dart';
import '../character.dart';
import '../tokens.g.dart';
import 'focus_halo.dart';
import 'glass.dart';

const _barInset = 4.0;
const _barMargin = 12.0;
const _iconSize = 24.0;
const _mediumWidth = 104.0;
const _expandedWidth = 220.0;

/// Zero quando o aparelho pede movimento reduzido.
Duration _slide(BuildContext context) =>
    $durationOverlay.resolve(context) == .zero
    ? .zero
    : const Duration(milliseconds: 300);

/// No Android, a barra de baixo é a `NavigationBar` nativa, como pede o Material 3.
bool _isMaterial(BuildContext context) =>
    Theme.of(context).platform == .android &&
    !AmilSurfaceStyle.isGlass(context);

/// Acima de 36 a barra já tem as pontas redondas.
double _radius(BuildContext context) => AmilSurfaceStyle.isGlass(context)
    ? 36
    : min($radius2xl.resolve(context).x * 1.5, 36);

class const AmilNavItem({
  required final String label,
  required final IconData icon,

  /// Ícone do item atual. Sem valor, usa [icon] preenchido, se a fonte permitir.
  final IconData? selectedIcon,
});

/// Navegação principal em volta do conteúdo.
///
/// Com largura de celular é uma barra embaixo: de vidro e sempre à vista no iOS,
/// a `NavigationBar` nativa no Android e uma barra flutuante nas outras
/// plataformas. Fora do iOS, some ao rolar para baixo e volta ao rolar para cima. No tablet é um painel lateral com ícone sobre o
/// rótulo, e no desktop o painel alarga. A largura considerada é a do próprio
/// widget, não a da tela.
///
/// O conteúdo passa por trás da barra. O `MediaQuery.padding` de baixo já conta
/// a altura dela, então `SafeArea` e listas sem `padding` próprio a respeitam.
class const AmilNavigation({
  required final List<AmilNavItem> items,
  required final int selected,
  required final ValueChanged<int> onSelect,
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  @override
  State<AmilNavigation> createState() => _AmilNavigationState();
}

class _AmilNavigationState extends State<AmilNavigation> {
  bool _barVisible = true;

  /// A barra só entra deslizando quando toma o lugar do painel.
  bool _hadPanel = false;

  void _setVisible(bool visible) {
    // No iOS a barra fica sempre à vista. Com leitor de tela, em todo lugar.
    if (Theme.of(context).platform == .iOS ||
        MediaQuery.accessibleNavigationOf(context)) {
      visible = true;
    }
    if (visible != _barVisible) setState(() => _barVisible = visible);
  }

  @override
  void didUpdateWidget(AmilNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) _barVisible = true;
  }

  bool _onScroll(Notification notification) {
    final (metrics, context) = switch (notification) {
      ScrollNotification(depth: 0, :final metrics, :final context) => (
        metrics,
        context,
      ),
      ScrollMetricsNotification(depth: 0, :final metrics, :final context) => (
        metrics,
        context,
      ),
      _ => (null, null),
    };
    if (metrics == null || metrics.axis != .vertical) {
      return false;
    }
    // Abas fora da tela continuam montadas, com o TickerMode desligado.
    if (context == null ||
        !TickerMode.getValuesNotifier(context).value.enabled) {
      return false;
    }

    _setVisible(switch (notification) {
      _ when metrics.maxScrollExtent <= metrics.minScrollExtent => true,
      UserScrollNotification(direction: ScrollDirection.reverse) => false,
      UserScrollNotification(direction: ScrollDirection.forward) => true,
      _ when metrics.pixels <= metrics.minScrollExtent => true,
      _ => _barVisible,
    });
    return false;
  }

  double _itemHeight(BuildContext context, {required bool horizontal}) {
    final style = (horizontal ? $label : $caption).resolve(context);
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return max(
      $touchTarget.resolve(context),
      $space2.resolve(context) * 2 +
          (horizontal
              ? max(_iconSize, line)
              : _iconSize + $space1.resolve(context) + line),
    ).ceilToDouble();
  }

  Widget _items(
    BuildContext context, {
    required Axis axis,
    required bool horizontal,
    required double gap,
    required double inset,
  }) => _ItemTrack(
    axis: axis,
    gap: gap,
    itemHeight: _itemHeight(context, horizontal: horizontal),
    selected: widget.selected,
    radius: max(0, _radius(context) - inset),
    children: [
      for (final (index, item) in widget.items.indexed)
        _Item(
          item: item,
          selected: index == widget.selected,
          horizontal: horizontal,
          radius: max(0, _radius(context) - inset),
          onTap: () {
            _setVisible(true);
            widget.onSelect(index);
          },
        ),
    ],
  );

  /// O painel entra e sai deslizando, e o conteúdo acompanha a largura dele.
  Widget _panel(BuildContext context, AdaptiveSize size) {
    final margin = $space3.resolve(context);
    final inset = $space2.resolve(context);
    final edges = MediaQuery.paddingOf(context).left + margin * 2;
    final compact = size == .compact;
    return TweenAnimationBuilder<double>(
      tween: Tween(
        end: switch (size) {
          .compact => 0,
          .medium => edges + _mediumWidth,
          .expanded => edges + _expandedWidth,
        },
      ),
      duration: _slide(context),
      curve: Easings.out,
      builder: (context, width, _) => width == 0
          ? const SizedBox.shrink()
          : SizedBox(
              width: width,
              child: OverflowBox(
                alignment: .topRight,
                minWidth: max(width, edges + _mediumWidth),
                maxWidth: max(width, edges + _mediumWidth),
                // Na saída, a barra de baixo já assumiu a navegação.
                child: ExcludeFocus(
                  excluding: compact,
                  child: ExcludeSemantics(
                    excluding: compact,
                    child: IgnorePointer(
                      ignoring: compact,
                      child: SafeArea(
                        right: false,
                        child: Padding(
                          padding: .all(margin),
                          child: _Bar(
                            child: SingleChildScrollView(
                              padding: .all(inset),
                              child: _items(
                                context,
                                axis: .vertical,
                                horizontal: size == .expanded,
                                gap: inset,
                                inset: inset,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  /// Cresce com o texto, para o rótulo não ser cortado.
  double _materialHeight(BuildContext context) => max(
    64,
    _itemHeight(context, horizontal: false) + _barInset * 3,
  ).toDouble();

  /// Da cor do fundo, separada do conteúdo só por uma linha.
  Widget _materialBar(BuildContext context) => DecoratedBox(
    position: .foreground,
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(
          color: $border.resolve(context),
          width: $borderWidth.resolve(context),
        ),
      ),
    ),
    child: NavigationBar(
      height: _materialHeight(context),
      selectedIndex: widget.selected,
      onDestinationSelected: (index) {
        _setVisible(true);
        widget.onSelect(index);
      },
      destinations: [
        for (final item in widget.items)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selectedIcon ?? item.icon, fill: 1),
            label: item.label,
          ),
      ],
    ),
  );

  Widget _bottomBar(BuildContext context, double itemHeight) {
    final selected = widget.selected;
    final height = itemHeight + _barInset * 2;
    if (!AmilSurfaceStyle.isGlass(context) ||
        selected < 0 ||
        selected >= widget.items.length) {
      return _Bar(
        child: Padding(
          padding: const .all(_barInset),
          child: _items(
            context,
            axis: .horizontal,
            horizontal: false,
            gap: _barInset,
            inset: _barInset,
          ),
        ),
      );
    }
    final active = $primarySoftForeground.resolve(context);
    final idle = $foreground.resolve(context);
    final label = $caption.resolve(context);
    return GlassTheme(
      data: GlassThemeData(brightness: Theme.of(context).brightness),
      child: GlassTabBar.bottom(
        selectedIndex: selected,
        onTabSelected: (index) {
          _setVisible(true);
          widget.onSelect(index);
        },
        quality: .premium,
        settings: glassSettings(context, const [$foreground]),
        horizontalPadding: 0,
        verticalPadding: 0,
        barHeight: height,
        barBorderRadius: height / 2,
        iconSize: _iconSize,
        labelFontSize: label.fontSize!,
        indicatorColor: $primarySoft.resolve(context),
        selectedIconColor: active,
        unselectedIconColor: idle,
        selectedLabelStyle: label.copyWith(color: active, fontWeight: .w600),
        unselectedLabelStyle: label.copyWith(color: idle, fontWeight: .w500),
        tabs: [
          for (final item in widget.items)
            GlassTab(
              label: item.label,
              icon: Icon(item.icon),
              activeIcon: Icon(item.selectedIcon ?? item.icon, fill: 1),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = AdaptiveSize.fromWidth(constraints.maxWidth);
      final compact = size == .compact;
      final media = MediaQuery.of(context);
      final showBar = compact && media.viewInsets.bottom == 0;
      final material =
          _isMaterial(context) &&
          widget.items.length > 1 &&
          widget.selected >= 0 &&
          widget.selected < widget.items.length;
      final bottom = max(media.padding.bottom, _barMargin);
      final height = _itemHeight(context, horizontal: false);
      _hadPanel |= !compact;
      final padding = compact
          ? media.padding.copyWith(
              bottom: showBar
                  ? material
                        ? media.padding.bottom + _materialHeight(context)
                        : bottom + height + _barInset * 2 + _barMargin
                  : null,
            )
          : media.padding.copyWith(left: 0);

      return Row(
        crossAxisAlignment: .start,
        children: [
          _panel(context, size),
          Expanded(
            key: const ValueKey('content'),
            child: Stack(
              fit: .expand,
              children: [
                NotificationListener<Notification>(
                  onNotification: _onScroll,
                  child: MediaQuery(
                    data: media.copyWith(padding: padding),
                    child: widget.child,
                  ),
                ),
                if (showBar)
                  Positioned(
                    left: material ? 0 : $space4.resolve(context),
                    right: material ? 0 : $space4.resolve(context),
                    bottom: material ? 0 : bottom,
                    child: Focus(
                      canRequestFocus: false,
                      skipTraversal: true,
                      onFocusChange: (focused) {
                        if (focused) _setVisible(true);
                      },
                      child: _Entrance(
                        animate: _hadPanel,
                        child: AnimatedSlide(
                          offset: _barVisible ? .zero : const Offset(0, 2),
                          duration: _slide(context),
                          curve: Easings.out,
                          child: material
                              // A NavigationBar reserva também a margem do topo.
                              ? MediaQuery.removePadding(
                                  context: context,
                                  removeTop: true,
                                  child: _materialBar(context),
                                )
                              : Center(
                                  heightFactor: 1,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 440,
                                    ),
                                    child: _bottomBar(context, height),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Sobe de fora da tela uma vez, ao aparecer.
class const _Entrance({
  required final bool animate,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: animate ? 2 : 0, end: 0),
    duration: _slide(context),
    curve: Easings.out,
    builder: (context, offset, child) =>
        FractionalTranslation(translation: Offset(0, offset), child: child),
    child: child,
  );
}

/// Itens do mesmo tamanho, com um destaque só, que desliza até o atual.
class const _ItemTrack({
  required final Axis axis,
  required final double gap,
  required final double itemHeight,
  required final int selected,
  required final double radius,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final count = children.length;
      final vertical = axis == .vertical;
      final width = vertical
          ? constraints.maxWidth
          : (constraints.maxWidth - gap * (count - 1)) / count;
      final step = (vertical ? itemHeight : width) + gap;
      return SizedBox(
        height: vertical ? step * count - gap : itemHeight,
        child: Stack(
          children: [
            if (selected >= 0 && selected < count)
              // Anima o índice, não a posição, para o destaque acompanhar na hora
              // uma mudança de largura.
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: selected.toDouble()),
                  duration: _slide(context),
                  curve: Easings.out,
                  builder: (context, position, child) => Stack(
                    children: [
                      PositionedDirectional(
                        start: vertical ? 0 : step * position,
                        top: vertical ? step * position : 0,
                        width: width,
                        height: itemHeight,
                        child: child!,
                      ),
                    ],
                  ),
                  child: DecoratedBox(
                    key: const ValueKey('selection'),
                    decoration: ShapeDecoration(
                      color: $primarySoft.resolve(context),
                      shape: AmilSurfaceStyle.cornerOf(context)
                          .border(.circular(radius)),
                    ),
                  ),
                ),
              ),
            for (final (index, child) in children.indexed)
              PositionedDirectional(
                start: vertical ? 0 : step * index,
                top: vertical ? step * index : 0,
                width: width,
                height: itemHeight,
                child: child,
              ),
          ],
        ),
      );
    },
  );
}

class const _Bar({required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AmilGlass(
    borderRadius: .circular(_radius(context)),
    texts: const [$foreground],
    child: child,
  );
}

class const _Item({
  required final AmilNavItem item,
  required final bool selected,
  required final bool horizontal,
  required final double radius,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: NakedButton(
      onPressed: onTap,
      semanticLabel: item.label,
      builder: (context, state, _) => FocusHalo(
        focused: state.isFocused,
        radius: radius,
        child: AnimatedContainer(
          duration: $durationFast.resolve(context),
          curve: Easings.out,
          padding: .symmetric(
            horizontal: (horizontal ? $space3 : $space1).resolve(context),
          ),
          decoration: ShapeDecoration(
            color: $accent
                .resolve(context)
                .withValues(alpha: state.isHovered && !selected ? 1 : 0),
            shape: AmilSurfaceStyle.cornerOf(context).border(.circular(radius)),
          ),
          child: AnimatedScale(
            scale: state.isPressed ? 0.96 : 1,
            duration: $durationFast.resolve(context),
            curve: Easings.out,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: selected ? 1 : 0),
              duration: $durationOverlay.resolve(context),
              curve: Easings.out,
              builder: (context, progress, _) => _content(context, progress),
            ),
          ),
        ),
      ),
    ),
  );

  /// [progress] vai de zero, fora da seleção, a um, selecionado.
  Widget _content(BuildContext context, double progress) {
    final color = Color.lerp(
      // No vidro, o cinza perderia contraste com o que passa por trás.
      (AmilSurfaceStyle.isGlass(context) ? $foreground : $mutedForeground)
          .resolve(context),
      $primarySoftForeground.resolve(context),
      progress,
    );
    final icon = Icon(
      progress > 0.5 ? item.selectedIcon ?? item.icon : item.icon,
      size: _iconSize,
      fill: progress,
      color: color,
    );
    final label = Text(
      item.label,
      maxLines: 1,
      overflow: .ellipsis,
      style: (horizontal ? $label : $caption)
          .resolve(context)
          .copyWith(
            color: color,
            fontWeight: selected ? .w600 : .w500,
            fontVariations: [FontVariation('wght', 500 + 100 * progress)],
          ),
    );
    return horizontal
        ? Row(
            spacing: $space3.resolve(context),
            children: [
              icon,
              Flexible(child: label),
            ],
          )
        : Column(
            mainAxisAlignment: .center,
            spacing: $space1.resolve(context),
            children: [icon, label],
          );
  }
}
