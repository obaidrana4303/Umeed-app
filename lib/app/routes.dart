import 'package:get/get.dart';
import 'package:umeed_app/features/my_trees/view.dart';
import 'package:umeed_app/features/impact/view.dart';
import 'package:umeed_app/features/tree_details/view.dart';
import 'package:umeed_app/features/campaigns/view.dart';
import 'package:umeed_app/features/smart_map/view.dart';
import 'package:umeed_app/features/plant/view.dart';
import 'package:umeed_app/features/auth/login/view.dart';
import 'package:umeed_app/features/startup/view.dart';
import 'package:umeed_app/features/splash/view.dart';
import 'package:umeed_app/features/bottom_navigation.dart';
import 'package:umeed_app/features/home/view.dart';
import 'package:umeed_app/features/community/view.dart';
import 'package:umeed_app/features/profile/view.dart';
import 'package:umeed_app/features/edit_profile/view.dart';
import 'package:umeed_app/features/notifications/view.dart';
import 'package:umeed_app/features/about/view.dart';
import 'package:umeed_app/features/auth/signup/view.dart';
import 'package:umeed_app/features/create_campaign/view.dart';
import 'package:umeed_app/features/organizer_campaigns/view.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String startup = '/startup';
  static const String login = '/login';
  static const String home = '/home';
  static const String bottomNav = '/bottom-nav';
  static const String plant = '/plant';
  static const String myTrees = '/my-trees';
  static const String treeDetails = '/tree-details';
  static const String impact = '/impact';
  static const String campaigns = '/campaigns';
  static const String smartMap = '/smart-map';
  static const String community = '/community';
  static const String profile = '/profile';
  static const String editProfile = '/editProfile';
  static const String notifications = '/notifications';
  static const String about = '/about';
  static const String signup = '/signup';
  static const String createCampaign = '/createCampaign';
  static const String organizerCampaigns = '/organizer-campaigns';

  static List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: startup,
      page: () => StartupPage(),
    ),
    GetPage(
      name: login,
      page: () => LoginPage(),
    ),
    GetPage(
      name: home,
      page: () => HomePage(),
    ),
    GetPage(
      name: bottomNav,
      page: () => const BottomNav(),
    ),
    GetPage(
      name: plant,
      page: () => PlantPage(),
    ),
    GetPage(
      name: myTrees,
      page: () => MyTreesPage(),
    ),
    GetPage(
      name: treeDetails,
      page: () => TreeDetailsPage(),
    ),
    GetPage(
      name: impact,
      page: () => const ImpactPage(),
    ),
    GetPage(
      name: campaigns,
      page: () => CampaignsPage(),
    ),
    GetPage(
      name: smartMap,
      page: () => const SmartMapPage(),
    ),
    GetPage(
      name: community,
      page: () => CommunityPage(),
    ),
    GetPage(
      name: profile,
      page: () => const ProfilePage(),
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfilePage(),
    ),
    GetPage(
      name: notifications,
      page: () => NotificationsPage(),
    ),
    GetPage(
      name: about,
      page: () => const AboutPage(),
    ),
    GetPage(
      name: signup,
      page: () => SignupPage(),
    ),
    GetPage(
      name: createCampaign,
      page: () => const CreateCampaignPage(),
    ),
    GetPage(
      name: organizerCampaigns,
      page: () => OrganizerCampaignsPage(),
    ),
  ];
}
