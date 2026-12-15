/*
 *   Webkul Software.
 *   @package Mobikul Application Code.
 *   @Category Mobikul
 *   @author Webkul <support@webkul.com>
 *   @Copyright (c) Webkul Software Private Limited (https://webkul.com)
 *   @license https://store.webkul.com/license.html
 *   @link https://store.webkul.com/license.html
 */

import 'package:bagisto_app_demo/screens/home_page/data_model/theme_customization.dart';
import 'package:bagisto_app_demo/screens/home_page/utils/index.dart';
import 'package:bagisto_app_demo/screens/home_page/widget/service_content.dart';
import 'package:bagisto_app_demo/screens/home_page/widget/static_content_widget.dart';
import 'footer_links.dart';
import 'dart:developer';

class HomePageView extends StatefulWidget {
  final ThemeCustomDataModel? customHomeData;
  final bool isLoading;
  final bool isLogin;
  final GetDrawerCategoriesData? getCategoriesData;
  final HomePageBloc? homePageBloc;
  final bool callPreCache;

  const HomePageView(
    this.customHomeData,
    this.isLoading,
    this.getCategoriesData,
    this.isLogin,
    this.homePageBloc,
    this.callPreCache, {
    Key? key,
  }) : super(key: key);

  @override
  State<HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<HomePageView> {
  final _scrollController = ScrollController();
  List<double> htmlHeight = [];

  @override
  void initState() {
    htmlHeight = List.generate(
        widget.customHomeData?.themeCustomization?.length ?? 0, (index) => 1);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Theme.of(context).colorScheme.onPrimary,
      child: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...getHomepageView(
                    widget.customHomeData, MediaQuery.of(context).size),
              ],
            ),
          ),
          Visibility(
              visible: widget.isLoading,
              child: const Align(
                alignment: Alignment.center,
                child: SizedBox(child: Loader()),
              ))
        ],
      ),
      onRefresh: () {
        HomePageBloc homePageBloc = context.read<HomePageBloc>();
        homePageBloc.add(FetchHomeCustomData());
        return Future.delayed(const Duration(seconds: 4), () {});
      },
    );
  }

  Widget buildCategories(Size size) {
    return (widget.getCategoriesData?.data ?? []).isNotEmpty
        ? Container(
            color: Theme.of(context).colorScheme.secondaryContainer,
            constraints: BoxConstraints(
              maxHeight: 190,
              maxWidth: AppSizes.screenWidth,
            ),
            child: ListView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: widget.getCategoriesData?.data?.length ?? 0,
                itemBuilder: (context, index) {
                  HomeCategories? item = widget.getCategoriesData?.data?[index];

                  return GestureDetector(
                    onTap: () {
                      if ((item?.children ?? []).isNotEmpty) {
                        Navigator.pushNamed(context, drawerSubCategoryScreen,
                            arguments: CategoriesArguments(
                                categorySlug: item?.slug,
                                title: item?.name,
                                id: item?.id.toString(),
                                image: item?.bannerUrl ?? "",
                                parentId: "1"));
                      } else {
                        Navigator.pushNamed(context, categoryScreen,
                            arguments: CategoriesArguments(
                                categorySlug: item?.slug,
                                title: item?.name,
                                id: item?.id,
                                image: item?.bannerUrl));
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(top: AppSizes.spacingWide),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spacingNormal),
                      child: item?.id != "1"
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: AppSizes.spacingWide * 5,
                                  width: AppSizes.spacingWide * 5,
                                  child: ClipOval(
                                    child: ImageView(
                                      url: item?.logoUrl ?? "",
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: AppSizes.spacingLarge,
                                ),
                                Text(item?.name ?? "",
                                    style:
                                        Theme.of(context).textTheme.labelLarge,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis)
                              ],
                            )
                          : Container(),
                    ),
                  );
                }),
          )
        : const SizedBox();
  }

  List<Widget> getHomepageView(
      ThemeCustomDataModel? customHomeData, Size size) {
    List<Widget> homeWidgets = [];
    final footerWidgets = <Widget>[];
    int index = 0;

    customHomeData?.themeCustomization?.forEach((element) {
      switch (element.type) {
        case 'footer_links':
          footerWidgets.add(Column(
            children: [
              RecentView(
                isLogin: widget.isLogin,
              ),
              const SizedBox(
                height: AppSizes.spacingNormal,
              ),
              if (GlobalData.allProducts?.isNotEmpty == true)
                buildReachBottomView(context, _scrollController)
            ],
          ));
          footerWidgets.add(FooterColumnsScreen(
            element.translations?.firstOrNull?.options,
            title: element.name,
            homePageBloc: widget.homePageBloc,
          ));
          break;
        case 'services_content':
          homeWidgets.add(ServiceGridScreen(
              element.translations?.firstOrNull?.options?.services));
          break;
        case "image_carousel":
          homeWidgets.add(CarousalSlider(
            sliders: element,
          ));
          break;
        case "static_content":
          log("Static Content: ${element.translations?.firstOrNull?.options?.css}");
          log("Static html: ${element.translations?.firstOrNull?.options?.html}");
          log("links: ${element.translations?.firstOrNull?.options?.links}");
          homeWidgets.add(StaticContentWidget(
              key: ValueKey('static_${element.id}'),
              html: element.translations?.firstOrNull?.options?.html ?? "",
              css: element.translations?.firstOrNull?.options?.css ?? "",
              links: element.translations?.firstOrNull?.options?.links));

          break;

        case "category_carousel":
          // Categories remain available from the drawer; they are not shown
          // as a carousel on the mobile home page.
          break;

        case "product_carousel":
          // Product sections are rendered below from the shared, fixed
          // mobile catalog so web-only theme changes cannot hide them.
          break;
      }
      index++;
    });

    homeWidgets.addAll([
      _productSection("mobile_new_products", "Nuevos productos", [
        {"key": "new", "value": "1"}
      ]),
      _productSection("mobile_featured_products", "Destacados", [
        {"key": "featured", "value": "1"}
      ]),
      _productSection("mobile_all_products", "Todos los productos", const []),
    ]);

    // The footer must always remain after the product catalog.
    homeWidgets.addAll(footerWidgets);

    return homeWidgets;
  }

  Widget _productSection(
      String id, String title, List<Map<String, dynamic>> filters) {
    final products = GlobalData.allProducts[id]?.data;
    if (products?.isEmpty ?? true) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: (MediaQuery.of(context).size.width / 1.5) + 220,
      child: NewProductView(
        title: title,
        isLogin: widget.isLogin,
        model: products,
        callPreCache: widget.callPreCache,
        filters: filters,
      ),
    );
  }
}
