import 'package:bagisto_app_demo/screens/home_page/data_model/theme_customization.dart';
import '../utils/index.dart';

class FooterColumnsScreen extends StatefulWidget {
  final Options? options;
  final String? title;
  final HomePageBloc? homePageBloc;
  const FooterColumnsScreen(this.options,
      {super.key, this.title, this.homePageBloc});

  @override
  State<FooterColumnsScreen> createState() => _FooterColumnsScreenState();
}

class _FooterColumnsScreenState extends State<FooterColumnsScreen>
    with EmailValidator {
  final emailController = TextEditingController();
  final _signUpFormKey = GlobalKey<FormState>();

  Widget buildColumn(List<ColumnModel>? items, BuildContext context) {
    if (items == null || items.isEmpty) return const SizedBox();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) {
          return GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, commonWebView, arguments: item);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Text(
                item.title ?? '',
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            showTrailingIcon: true,
            collapsedIconColor: Theme.of(context).iconTheme.color,
            iconColor: Theme.of(context).iconTheme.color,
            title: Text(widget.title ?? ""),
            childrenPadding: EdgeInsets.symmetric(horizontal: 16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildColumn(widget.options?.column1, context),
                  const SizedBox(width: 16),
                  buildColumn(widget.options?.column2, context),
                  const SizedBox(width: 16),
                  buildColumn(widget.options?.column3, context),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
