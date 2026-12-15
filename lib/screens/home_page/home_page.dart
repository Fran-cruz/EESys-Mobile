/*
 *   Webkul Software.
 *   @package Mobikul Application Code.
 *   @Category Mobikul
 *   @author Webkul <support@webkul.com>
 *   @Copyright (c) Webkul Software Private Limited (https://webkul.com)
 *   @license https://store.webkul.com/license.html
 *   @link https://store.webkul.com/license.html
 */

import 'dart:async';
import 'dart:io';
import 'package:bagisto_app_demo/screens/home_page/utils/index.dart';
import 'data_model/theme_customization.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoggedIn = false, isLoading = false, callPreCache = true;
  String? customerUserName, image, customerLanguage, customerCurrency;
  HomePageBloc? homePageBloc;
  AddToCartModel? addToCartModel;
  ThemeCustomDataModel? customHomeData;
  CurrencyLanguageList? currencyLanguageList;
  GetDrawerCategoriesData? getHomeCategoriesData;
  AccountInfoModel? customerDetails;
  DrawerBloc? drawerBloc;

  @override
  void initState() {
    _registerStreamListener();
    _fetchSharedPreferenceData();
    drawerBloc = context.read<DrawerBloc>();
    getCartCount().then((value) {
      GlobalData.cartCountController.sink.add(value);
    });
    customerLanguage = appStoragePref.getLanguageName();
    customerCurrency = appStoragePref.getCurrencyLabel();
    fetchHomepageData();
    fetchOfflineProductData();
    GlobalData.locale = appStoragePref.getCustomerLanguage();
    super.initState();
  }

  Future<int> getCartCount() async {
    return appStoragePref.getCartCount();
  }

  fetchHomepageData() async {
    homePageBloc = context.read<HomePageBloc>();
    homePageBloc?.add(FetchHomeCustomData());
  }

  fetchOfflineProductData() async {
    GlobalData.categoriesDrawerData = appStoragePref.getDrawerCategories();
  }

  @override
  Widget build(BuildContext context) {
    return buildUI();
  }

  Widget buildUI() {
    return Scaffold(
      drawer: _drawerData(context),
      body: SafeArea(
        child: Column(
          children: [
            _homeHeader(context),
            Expanded(child: buildView(context)),
          ],
        ),
      ),
    );
  }

  /// Cabecera con logo (reemplaza el appbar)
  Widget _homeHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF0F4C81).withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF0F4C81)),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          Image.asset('assets/images/logo.png', height: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Equipos Eléctricos',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: scheme.brightness == Brightness.dark
                      ? Colors.black
                      : const Color(0xFF0F4C81)),
            ),
          ),
        ],
      ),
    );
  }

  ///Drawer Bloc container
  _drawerData(BuildContext context) {
    return BlocConsumer<DrawerBloc, DrawerPageBaseState>(
      listener: (BuildContext context, DrawerPageBaseState state) {},
      builder: (BuildContext context, DrawerPageBaseState state) {
        if (state is FetchDrawerPageDataState) {
          if (state.status == DrawerStatus.success) {
            GlobalData.categoriesDrawerData = state.getCategoriesDrawerData;
            appStoragePref.setDrawerCategories(state.getCategoriesDrawerData);
          }
          drawerBloc?.add(CurrencyLanguageEvent());
        }
        if (state is FetchLanguageCurrencyState) {
          if (state.status == DrawerStatus.success) {
            GlobalData.rootCategoryId =
                state.currencyLanguageList?.rootCategoryId ?? 1;
            currencyLanguageList = state.currencyLanguageList;
            GlobalData.languageData = state.currencyLanguageList;
          }
        }

        return DrawerListView(
          isLoggedIn: isLoggedIn,
          customerUserName: customerUserName,
          image: image,
          customerCurrency: customerCurrency,
          currencyLanguageList: currencyLanguageList,
          customerDetails: customerDetails,
          customerLanguage: customerLanguage,
          loginCallback: (isLogged) {
            setState(() {
              isLoggedIn = isLogged;
              if (isLogged == false) {
                GlobalData.cartCountController.sink
                    .add(appStoragePref.getCartCount());
              }
            });
          },
        );
      },
    );
  }

  ///Home Bloc Container
  buildView(BuildContext context) {
    return BlocConsumer<HomePageBloc, HomePageBaseState>(
      listener: (BuildContext context, HomePageBaseState state) {
        if (state is AddToCartState) {
          homePageBloc?.add(OnClickLoaderEvent(isReqToShowLoader: false));
          if (state.status == Status.fail) {
            ShowMessage.errorNotification(
                state.graphQlBaseModel?.graphqlErrors ?? "", context);
          } else if (state.status == Status.success) {
            addToCartModel = state.graphQlBaseModel;
            ShowMessage.successNotification(
                state.graphQlBaseModel?.message ?? "", context);
            appStoragePref.setCartCount(addToCartModel?.cart?.itemsQty ?? 0);
            GlobalData.cartCountController.sink
                .add(addToCartModel?.cart?.itemsQty ?? 0);
          }
        } else if (state is FetchAddWishlistHomepageState) {
          if (state.status == Status.fail) {
            ShowMessage.errorNotification(state.error ?? "", context);
          } else if (state.status == Status.success) {
            ShowMessage.successNotification(
                state.response?.message ?? "", context);
          }
        } else if (state is RemoveWishlistState) {
          if (state.status == Status.fail) {
            ShowMessage.errorNotification(state.successMsg ?? "", context);
          } else if (state.status == Status.success) {
            ShowMessage.successNotification(
                state.response?.message ?? "", context);
          }
        }
        if (state is AddToCompareHomepageState) {
          if (state.status == Status.fail) {
            ShowMessage.errorNotification(state.error ?? "", context);
          } else if (state.status == Status.success) {
            ShowMessage.successNotification(state.successMsg ?? "", context);
          }
        }
        if (state is SubscribeNewsLetterState) {
          if (state.status == Status.fail) {
            ShowMessage.errorNotification(
                state.baseModel?.message ??
                    state.baseModel?.graphqlErrors ??
                    "",
                context);
          } else if (state.status == Status.success) {
            ShowMessage.successNotification(
                state.baseModel?.message ?? "", context);
          }
        }
      },
      builder: (BuildContext context, HomePageBaseState state) {
        return buildContainer(context, state);
      },
    );
  }

  ///Home Ui methods
  Widget buildContainer(BuildContext context, HomePageBaseState state) {
    if (state is ShowLoaderState) {
      return const HomePageLoader();
    }
    if (state is FetchAddWishlistHomepageState) {
      callPreCache = false;
      isLoading = false;
      if (state.status == Status.success) {
        GlobalData.cartCountController.sink.add(appStoragePref.getCartCount());
      }
    }
    if (state is RemoveWishlistState) {
      callPreCache = false;
      isLoading = false;
      if (state.status == Status.success) {
        GlobalData.cartCountController.sink.add(appStoragePref.getCartCount());
      }
    }
    if (state is AddToCompareHomepageState) {
      callPreCache = false;
      isLoading = false;
      if (state.status == Status.success) {
        GlobalData.cartCountController.sink.add(appStoragePref.getCartCount());
      }
    }

    if (state is AddToCartState) {
      callPreCache = false;
      if (state.status == Status.success) {
        isLoading = false;
        appStoragePref.setCartCount(addToCartModel?.cart?.itemsQty ?? 0);
        GlobalData.cartCountController.sink
            .add(addToCartModel?.cart?.itemsQty ?? 0);
      }
    }
    if (state is OnClickLoaderState) {
      isLoading = state.isReqToShowLoader ?? false;
    }

    /// all products state
    if (state is FetchAllProductsState) {
      callPreCache = true;
      if (state.status == Status.success) {}
      drawerBloc?.add(FetchDrawerPageEvent([
        {"key": '"status"', "value": '"1"'},
        {"key": '"locale"', "value": '"${GlobalData.locale}"'},
        {"key": '"parent_id"', "value": '"1"'}
      ]));
    }

    if (state is FetchCartCountState) {
      callPreCache = false;
      if (state.status == Status.success) {
        if (state.cartDetails != null) {
          appStoragePref.setCartCount(state.cartDetails?.itemsQty ?? 0);
          GlobalData.cartCountController.sink
              .add(state.cartDetails?.itemsQty ?? 0);
        }
      }
    }

    /// new sliders
    if (state is FetchHomeCustomDataState) {
      callPreCache = true;
      if (state.status == Status.success) {
        GlobalData.allProducts?.clear();
        customHomeData = state.homepageSliders;
        getHomePageData(customHomeData);
      } else if (state.status == Status.fail) {}
    }

    if (state is CustomerDetailsState) {
      callPreCache = false;
      if (state.status == Status.success) {
        customerDetails = state.accountInfoDetails;
        image = customerDetails?.imageUrl;
        appStoragePref.setCustomerDetails(customerDetails);
        appStoragePref.setCustomerImage(image ?? "");
      }
      if (state.status == Status.fail) {}
      homePageBloc?.add(CartCountEvent());
    }

    if (state is FetchHomeCategoriesState) {
      callPreCache = false;
      if (state.status == Status.success) {
        getHomeCategoriesData = state.getCategoriesData;
      }
      if (state.status == Status.fail) {}
      homePageBloc?.add(FetchCMSDataEvent());
    }
    if (state is FetchCMSDataState) {
      callPreCache = false;
      GlobalData.cmsData = state.cmsData;
      if (appStoragePref.getCustomerLoggedIn()) {
        homePageBloc?.add(CustomerDetailsEvent());
      } else {
        homePageBloc?.add(CartCountEvent());
      }
    }

    // Do not block the complete home screen while a product request is slow
    // or unavailable. Each product section renders as soon as its own data
    // arrives, and the rest of the store remains usable meanwhile.
    return SafeArea(
      child: HomePageView(customHomeData, isLoading, getHomeCategoriesData,
          isLoggedIn, homePageBloc, callPreCache),
    );
  }

  ///fetch data from shared pref
  _fetchSharedPreferenceData() async {
    bool isLogged = appStoragePref.getCustomerLoggedIn();
    if (isLogged) {
      String value = appStoragePref.getCustomerName();
      setState(() {
        customerUserName = value;
        isLoggedIn = isLogged;
      });
      String imageValue = appStoragePref.getCustomerImage();
      setState(() {
        image = imageValue;
        isLoggedIn = isLogged;
      });
    } else {
      setState(() {
        customerUserName = StringConstants.signInLabel.localized();
        isLoggedIn = isLogged;
      });
    }
  }

  _registerStreamListener() {
    GlobalData.productsStream.stream.listen((event) {
      if ((event?.data ?? []).isNotEmpty) {}
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  Future<void> getHomePageData(ThemeCustomDataModel? customHomeData) async {
    customHomeData ??= ThemeCustomDataModel(themeCustomization: []);
    this.customHomeData = customHomeData;
    if (mounted) {
      setState(() {});
    }

    final customizations = customHomeData.themeCustomization ??= [];
    {
      final productSections = customizations
          .where((element) => element.type == "product_carousel")
          .length;

      // The mobile home always keeps the three store sections available,
      // even when the web-only theme configuration omits one of them.
      if (productSections < 3) {
        customizations.addAll([
          ThemeCustomization(
            id: "mobile_new_products",
            type: "product_carousel",
            name: "Nuevos productos",
            translations: [
              Translations(
                localeCode: GlobalData.locale,
                options: Options(
                  title: "Nuevos productos",
                  filters: [Filters(key: "new", value: "1")],
                ),
              ),
            ],
          ),
          ThemeCustomization(
            id: "mobile_featured_products",
            type: "product_carousel",
            name: "Destacados",
            translations: [
              Translations(
                localeCode: GlobalData.locale,
                options: Options(
                  title: "Destacados",
                  filters: [Filters(key: "featured", value: "1")],
                ),
              ),
            ],
          ),
          ThemeCustomization(
            id: "mobile_all_products",
            type: "product_carousel",
            name: "Todos los productos",
            translations: [
              Translations(
                localeCode: GlobalData.locale,
                options: Options(title: "Todos los productos"),
              ),
            ],
          ),
        ].take(3 - productSections));
      }

      await Future.wait(
          customizations.map((element) async {
        List<Map<String, dynamic>>? filters = [];

        if (element.type == "category_carousel") {
          filters.clear();
          element.translations
              ?.firstWhereOrNull((e) => e.localeCode == GlobalData.locale)
              ?.options
              ?.filters
              ?.forEach((element) {
            filters.add(
                {"key": '"${element.key}"', "value": '"${element.value}"'});
          });
          homePageBloc?.add(FetchHomePageCategoriesEvent(filters: filters));
        } else if (element.type == "product_carousel") {
          filters.clear();
          element.translations
              ?.firstWhereOrNull((e) => e.localeCode == GlobalData.locale)
              ?.options
              ?.filters
              ?.forEach((element) {
            filters.add(
                {"key": '"${element.key}"', "value": '"${element.value}"'});
          });
          final id = element.id?.toString() ?? '';
          homePageBloc?.add(FetchAllProductsEvent(filters, id));
        }
      }));

      // Always load the three mobile sections using stable IDs. These are
      // independent from the web theme's configurable carousels.
      homePageBloc?.add(FetchAllProductsEvent(
          [{"key": '"new"', "value": '"1"'}], "mobile_new_products"));
      homePageBloc?.add(FetchAllProductsEvent([{
        "key": '"featured"',
        "value": '"1"'
      }], "mobile_featured_products"));
      homePageBloc?.add(
          FetchAllProductsEvent([], "mobile_all_products"));
    }
  }
}
