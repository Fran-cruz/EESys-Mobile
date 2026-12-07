/*
 *   Webkul Software.
 *   @package Mobikul Application Code.
 *   @Category Mobikul
 *   @author Webkul <support@webkul.com>
 *   @Copyright (c) Webkul Software Private Limited (https://webkul.com)
 *   @license https://store.webkul.com/license.html
 *   @link https://store.webkul.com/license.html
 */

import 'package:bagisto_app_demo/screens/cms_screen/utils/index.dart';

class CmsContent extends StatefulWidget {
  final String? title;
  final int? index;
  final int? id;
  const CmsContent({Key? key, this.title, this.id, this.index})
      : super(key: key);
  @override
  State<CmsContent> createState() => _CmsContentState();
}

class _CmsContentState extends State<CmsContent> {
  @override
  void initState() {
    CmsBloc cmsBloc = context.read<CmsBloc>();
    cmsBloc.add(FetchCmsDataEvent(widget.id.toString()));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? ""),
        centerTitle: false,
      ),
      body: _setCmsContent(context),
    );
  }

  ///cms bloc method
  _setCmsContent(BuildContext context) {
    return BlocConsumer<CmsBloc, CmsBaseState>(
      listener: (BuildContext context, CmsBaseState state) {},
      builder: (BuildContext context, CmsBaseState state) {
        return buildContainer(context, state);
      },
    );
  }

  ///build container method
  Widget buildContainer(BuildContext context, CmsBaseState state) {
    if (state is CmsInitialState) {
      return SingleChildScrollView(
        child: SkeletonLoader(
          highlightColor: Theme.of(context).highlightColor,
          baseColor: Theme.of(context).colorScheme.secondaryContainer,
          builder: Container(
            height: MediaQuery.of(context).size.height,
            color: Theme.of(context).colorScheme.secondaryContainer,
          ),
        ),
      );
    }
    if (state is FetchCmsDataState) {
      if (state.status == CmsStatus.success) {
        return _cmsContent(state.cmsData);
      }
      if (state.status == CmsStatus.fail) {
        return EmptyDataView();
      }
    }
    return const SizedBox();
  }

  _cmsContent(CmsPage? cmsData) {
    var title = cmsData?.translations
        ?.firstWhereOrNull((e) => e.locale == GlobalData.locale);

    final dark = Theme.of(context).brightness == Brightness.dark;
    final pageTitle = (widget.title ?? title?.name ?? "").trim();
    final html = _withoutDuplicateTitle(title?.htmlContent ?? "", pageTitle);

    const yellow = Color(0xFFF4B400);
    final ink = dark ? '#f1f5f9' : '#12324b';
    final text = dark ? '#d5dde6' : '#1f3a52';
    final accent = dark ? '#8fc2f0' : '#0f4c81';
    final line = dark ? '#334155' : '#e2e8f0';

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: dark
                      ? const [Color(0xFF0B385F), Color(0xFF1B1B1B)]
                      : const [Color(0xFFE8F3FB), Color(0xFFFFF8DF)],
                ),
                border: const Border(bottom: BorderSide(color: yellow, width: 4)),
              ),
              child: Text(
                pageTitle,
                style: TextStyle(
                  fontSize: 26,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: dark ? Colors.white : const Color(0xFF12324B),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: dark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0)),
                  boxShadow: dark
                      ? null
                      : const [
                          BoxShadow(
                              color: Color(0x140F4C81),
                              blurRadius: 24,
                              offset: Offset(0, 8)),
                        ],
                ),
                child: HtmlWidget(
                  html,
                  textStyle: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: dark ? const Color(0xFFD5DDE6) : const Color(0xFF1F3A52),
                  ),
                  customStylesBuilder: (element) {
                    switch (element.localName) {
                      case 'h2':
                        return {
                          'color': ink,
                          'font-size': '1.35em',
                          'font-weight': 'bold',
                          'margin': '1.4em 0 0.5em',
                          'padding-left': '10px',
                          'border-left': '5px solid #f4b400',
                        };
                      case 'h3':
                        return {
                          'color': accent,
                          'font-size': '1.15em',
                          'font-weight': 'bold',
                          'margin': '1.2em 0 0.4em',
                        };
                      case 'p':
                        return {'margin': '0 0 0.9em', 'color': text};
                      case 'a':
                        return {
                          'color': accent,
                          'font-weight': 'bold',
                          'text-decoration': 'underline',
                        };
                      case 'strong':
                      case 'b':
                        return {'color': ink};
                      case 'ul':
                      case 'ol':
                        return {'margin': '0 0 1em'};
                      case 'li':
                        return {'margin': '0 0 0.35em', 'color': text};
                      case 'blockquote':
                        return {
                          'margin': '0 0 1em',
                          'padding': '10px 14px',
                          'border-left': '4px solid #0f4c81',
                          'background-color': dark ? '#0f2740' : '#f3f8fc',
                        };
                      case 'table':
                        return {'margin': '0 0 1em', 'border': '1px solid $line'};
                      case 'th':
                        return {
                          'padding': '8px 10px',
                          'border': '1px solid $line',
                          'font-weight': 'bold',
                          'color': ink,
                          'background-color': dark ? '#16324d' : '#e8f3fb',
                        };
                      case 'td':
                        return {
                          'padding': '8px 10px',
                          'border': '1px solid $line',
                        };
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// La página web oculta el primer título (ya está en la franja superior);
  /// aquí se quita para no repetirlo.
  String _withoutDuplicateTitle(String html, String title) {
    final m = RegExp(r'^\s*<h[12][^>]*>(.*?)</h[12]>', dotAll: true)
        .firstMatch(html);
    if (m == null) return html;
    final inner = m.group(1)!.replaceAll(RegExp(r'<[^>]*>'), '').trim();
    if (inner.toLowerCase() == title.toLowerCase()) {
      return html.substring(m.end);
    }
    return html;
  }
}
