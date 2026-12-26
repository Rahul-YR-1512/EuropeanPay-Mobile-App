
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'dart:async';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EuropeanPayApp());
}

// ============================================================
// EUROPEAN PAY DESIGN SYSTEM - DEEP TEAL / GRAPHITE / SILVER
// ============================================================

class C {
  static const bg = Color(0xFF0B1215);
  static const deepTeal = Color(0xFF064E50);
  static const graphite = Color(0xFF172329);
  static const card = Color(0xFF1C2B31);
  static const teal = Color(0xFF54C7B2);
  static const silver = Color(0xFFD6DEE5);
  static const white = Color(0xFFF5F8F8);
  static const muted = Color(0xFFA6B5B8);
  static const green = Color(0xFF35C99A);
  static const red = Color(0xFFF16B78);
  static const border = Color(0x3354C7B2);
}

class EuropeanPayApp extends StatelessWidget {
  const EuropeanPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'European Pay',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: C.bg,
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: C.teal,
          surface: C.graphite,
        ),
        useMaterial3: true,
      ),
      home: const WalletHome(),
    );
  }
}

// ============================================================
// ANIMATED BACKGROUND
// ============================================================

class PremiumBackground extends StatefulWidget {
  const PremiumBackground({super.key});

  @override
  State<PremiumBackground> createState() => _PremiumBackgroundState();
}

class _PremiumBackgroundState extends State<PremiumBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget glow(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            C.teal.withValues(alpha: opacity),
            C.teal.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Stack(
          children: [
            Container(color: C.bg),
            Positioned(
              top: -110 + controller.value * 45,
              right: -100,
              child: glow(280, 0.13),
            ),
            Positioned(
              bottom: 60,
              left: -150 + controller.value * 50,
              child: glow(300, 0.09),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================
// GLASS CARD
// ============================================================

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: C.graphite.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: C.border),
            boxShadow: [
              BoxShadow(
                color: C.teal.withValues(alpha: 0.035),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ============================================================
// MAIN WALLET SCREEN
// ============================================================

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}
Timer? _timer;
class _WalletHomeState extends State<WalletHome>
    with TickerProviderStateMixin {
  late AnimationController glow;
  late AnimationController balanceController;
  late Animation<double> balance;

  int selectedTab = 0;
  bool showBalance = true;

 @override
void initState() {
  super.initState();

  glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  balanceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  balance = Tween<double>(begin: 0, end: 2450).animate(
    CurvedAnimation(
      parent: balanceController,
      curve: Curves.easeOutCubic,
    ),
  );

  Future.delayed(const Duration(milliseconds: 400), () {
    if (mounted) {
      balanceController.forward();
    }
  });
}
  @override
void dispose() {
  glow.dispose();
  balanceController.dispose();
  super.dispose();
}

void open(Widget page) {
  Navigator.push(
    context,
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (_, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const PremiumBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(21, 18, 21, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header(),
                  const SizedBox(height: 31),
                  welcome(),
                  const SizedBox(height: 24),
                  walletCard(),
                  const SizedBox(height: 30),
                  sectionHeading('Quick actions', 'Everything in one place'),
                  const SizedBox(height: 17),
                  quickActions(),
                  const SizedBox(height: 30),
                  membershipCard(),
                  const SizedBox(height: 30),
                  activitySection(),
                  const SizedBox(height: 25),
                  rewardBanner(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomNavigation(),
    );
  }

  Widget header() {
    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [C.teal, C.deepTeal],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: C.teal.withValues(alpha: 0.2),
                blurRadius: 16,
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: C.white,
            size: 23,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EUROPEAN PAY',
              style: TextStyle(
                color: C.silver,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            Text(
              'PREMIUM WALLET',
              style: TextStyle(
                color: C.teal,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: () => info(
            context,
            'Notifications',
            'You are all caught up.',
          ),
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: C.silver,
          ),
        ),
        CircleAvatar(
          radius: 19,
          backgroundColor: C.card,
          child: const Text(
            'M',
            style: TextStyle(
              color: C.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget welcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome, Mark!',
          style: TextStyle(
            color: C.white,
            fontSize: 25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Your rewards. Your financial lifestyle.',
          style: TextStyle(color: C.muted, fontSize: 13),
        ),
      ],
    );
  }

  Widget walletCard() {
    return AnimatedBuilder(
      animation: glow,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF12645F),
                Color(0xFF173D40),
                Color(0xFF172329),
              ],
            ),
            border: Border.all(
              color: C.teal.withValues(alpha: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: C.teal.withValues(
                  alpha: 0.08 + glow.value * 0.12,
                ),
                blurRadius: 30,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                top: -35,
                child: Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: C.teal.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'TOTAL REWARD BALANCE • SAMPLE',
                        style: TextStyle(
                          color: C.silver,
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          setState(() => showBalance = !showBalance);
                        },
                        icon: Icon(
                          showBalance
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: C.silver,
                          size: 19,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AnimatedBuilder(
                    animation: balance,
                    builder: (context, child) {
                      return Text(
                        showBalance
                            ? '${balance.value.toInt()} PTS'
                            : '•••••• PTS',
                        style: const TextStyle(
                          color: C.white,
                          fontSize: 35,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Illustrative display only • not a conversion rate',
                    style: TextStyle(color: C.silver, fontSize: 12),
                  ),
                  const SizedBox(height: 27),
                  Divider(color: C.teal.withValues(alpha: 0.3)),
                  const SizedBox(height: 13),
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: C.teal, size: 17),
                      SizedBox(width: 8),
                      Text(
                        'PREMIUM REWARDS',
                        style: TextStyle(
                          color: C.silver,
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'EP WALLET',
                        style: TextStyle(
                          color: C.muted,
                          fontSize: 10,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: C.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(color: C.muted, fontSize: 12),
        ),
      ],
    );
  }

  Widget quickActions() {
    final items = [
      [Icons.account_balance_wallet_outlined, 'Withdraw'],
      [Icons.card_giftcard_rounded, 'Rewards'],
      [Icons.person_add_alt_1_rounded, 'Invite'],
      [Icons.history_rounded, 'Activity'],
    ];
    final pages = [
      const WithdrawalScreen(),
      const RewardsScreen(),
      const InviteScreen(),
      const ActivityScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 350 ? 2 : 4;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
            mainAxisExtent: 88,
          ),
          itemBuilder: (context, index) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.88, end: 1),
              duration: Duration(milliseconds: 450 + index * 100),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: () => open(pages[index]),
                child: Column(
                  children: [
                    Container(
                      height: 57,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: C.graphite,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: C.border),
                      ),
                      child: Icon(
                        items[index][0] as IconData,
                        color: C.teal,
                        size: 23,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      items[index][1] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: C.muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget membershipCard() {
    return GestureDetector(
      onTap: () => open(const MembershipScreen()),
      child: GlassCard(
        child: Column(
          children: [
            const Row(
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: C.teal,
                  size: 25,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Premium Membership',
                    style: TextStyle(
                      color: C.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'VIEW',
                  style: TextStyle(
                    color: C.teal,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
                Icon(Icons.chevron_right, color: C.teal),
              ],
            ),
            const SizedBox(height: 19),
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Membership progress',
                    style: TextStyle(color: C.muted, fontSize: 11),
                  ),
                ),
                Text(
                  '75%',
                  style: TextStyle(
                    color: C.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 0.75),
              duration: const Duration(milliseconds: 1500),
              builder: (context, value, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 7,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation(C.teal),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget activitySection() {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent activity',
                style: TextStyle(
                  color: C.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () => open(const ActivityScreen()),
              child: const Text(
                'See all',
                style: TextStyle(color: C.teal),
              ),
            ),
          ],
        ),
        const ActivityTile(
          title: 'Shopping reward',
          subtitle: 'Sample transaction',
          amount: '+120 PTS',
          positive: true,
          icon: Icons.shopping_bag_outlined,
        ),
        const ActivityTile(
          title: 'Reward redemption',
          subtitle: 'Sample transaction',
          amount: '-250 PTS',
          positive: false,
          icon: Icons.card_giftcard_outlined,
        ),
        const ActivityTile(
          title: 'Welcome bonus',
          subtitle: 'Sample transaction',
          amount: '+500 PTS',
          positive: true,
          icon: Icons.stars_rounded,
        ),
      ],
    );
  }

  Widget rewardBanner() {
    return GestureDetector(
      onTap: () => open(const RewardProgrammeScreen()),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [C.deepTeal, C.graphite],
          ),
          border: Border.all(color: C.border),
        ),
        child: const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MORE THAN A WALLET',
                    style: TextStyle(
                      color: C.teal,
                      fontSize: 10,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Discover your\nreward programme',
                    style: TextStyle(
                      color: C.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Explore benefits  →',
                    style: TextStyle(color: C.teal, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.diamond_outlined,
              size: 65,
              color: C.teal,
            ),
          ],
        ),
      ),
    );
  }

  Widget bottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: C.graphite,
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(child: navItem(Icons.home_rounded, 'Home', 0)),
              Expanded(child: navItem(Icons.history_rounded, 'Activity', 1)),
              Expanded(child: navItem(Icons.card_giftcard_rounded, 'Rewards', 2)),
              Expanded(child: navItem(Icons.person_outline_rounded, 'Profile', 3)),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    final active = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() => selectedTab = index);
        if (index == 1) open(const ActivityScreen());
        if (index == 2) open(const RewardsScreen());
        if (index == 3) open(const ProfileScreen());
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: active
              ? C.teal.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? C.teal : C.muted,
              size: 21,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? C.teal : C.muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ACTIVITY COMPONENT
// ============================================================

class ActivityTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final bool positive;
  final IconData icon;

  const ActivityTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.positive,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: C.teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: C.teal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: C.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: C.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: TextStyle(
                color: positive ? C.green : C.red,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SHARED PAGE LAYOUT
// ============================================================

class PageScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const PageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const PremiumBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                MediaQuery.sizeOf(context).width < 380 ? 14 : 20,
                14,
                MediaQuery.sizeOf(context).width < 380 ? 14 : 20,
                35,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: C.teal,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: C.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: C.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 1. REWARDS ACTIVITY
// ============================================================

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Rewards Activity',
      subtitle: 'Track your wallet transactions',
      child: Column(
        children: [
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVITY OVERVIEW • SAMPLE DATA',
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 17),
                Wrap(
                  spacing: 18,
                  runSpacing: 12,
                  children: [
                    Stat('Earned*', '620 PTS'),
                    Stat('Redeemed*', '250 PTS'),
                    Stat('Balance*', '2,450 PTS'),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '*All totals and transaction values are illustrative sample data for this prototype.',
                  style: TextStyle(color: C.muted, fontSize: 10, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          const ActivityTile(
            title: 'Shopping reward',
            subtitle: 'Sample transaction',
            amount: '+120 PTS',
            positive: true,
            icon: Icons.shopping_bag_outlined,
          ),
          const ActivityTile(
            title: 'Reward redemption',
            subtitle: 'Sample transaction',
            amount: '-250 PTS',
            positive: false,
            icon: Icons.card_giftcard_outlined,
          ),
          const ActivityTile(
            title: 'Welcome bonus',
            subtitle: 'Sample transaction',
            amount: '+500 PTS',
            positive: true,
            icon: Icons.stars_rounded,
          ),
          const ActivityTile(
            title: 'Membership bonus',
            subtitle: 'Sample transaction',
            amount: '+300 PTS',
            positive: true,
            icon: Icons.workspace_premium,
          ),
        ],
      ),
    );
  }
}

class Stat extends StatelessWidget {
  final String label;
  final String value;

  const Stat(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: C.muted, fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: C.teal,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// 2. MEMBERSHIP
// ============================================================

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Membership',
      subtitle: 'Your premium rewards experience',
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF176E68),
                  Color(0xFF173D40),
                  C.graphite,
                ],
              ),
              border: Border.all(color: C.teal),
              boxShadow: [
                BoxShadow(
                  color: C.teal.withValues(alpha: 0.09),
                  blurRadius: 25,
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: C.silver,
                  size: 45,
                ),
                SizedBox(height: 38),
                Text(
                  'EUROPEAN PAY',
                  style: TextStyle(
                    color: C.silver,
                    fontSize: 11,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'PREMIUM MEMBER',
                  style: TextStyle(
                    color: C.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 23,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Membership details are illustrative.',
                  style: TextStyle(color: C.silver, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MEMBERSHIP PROGRESS',
                  style: TextStyle(
                    color: C.teal,
                    fontSize: 11,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 18),
                Text(
                  '75% completed',
                  style: TextStyle(
                    color: C.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 15),
                ProgressBar(),
                SizedBox(height: 14),
                Text(
                  'Illustrative progress only; not an official membership measure.',
                  style: TextStyle(color: C.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAMPLE BENEFITS • NOT OFFICIALLY CONFIRMED',
                  style: TextStyle(color: C.muted, fontSize: 10, letterSpacing: 0.5),
                ),
                SizedBox(height: 10),
                Benefit(Icons.stars_rounded, 'Exclusive rewards'),
                Divider(color: C.border),
                Benefit(Icons.card_giftcard, 'Special offers'),
                Divider(color: C.border),
                Benefit(Icons.diamond_outlined, 'Premium experience'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 0.75),
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 9,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation(C.teal),
          ),
        );
      },
    );
  }
}

class Benefit extends StatelessWidget {
  final IconData icon;
  final String title;

  const Benefit(this.icon, this.title, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: C.teal),
          const SizedBox(width: 13),
          Text(
            title,
            style: const TextStyle(color: C.white, fontSize: 13),
          ),
          const Spacer(),
          const Icon(
            Icons.info_outline_rounded,
            color: C.muted,
            size: 18,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 3. WITHDRAWAL
// ============================================================

class WithdrawalScreen extends StatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen> {
  final amount = TextEditingController();
  String method = 'Bank transfer';

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Withdraw',
      subtitle: 'Manage your reward withdrawal',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AVAILABLE REWARD BALANCE',
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 10,
                    letterSpacing: 1.3,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  '2,450 PTS',
                  style: TextStyle(
                    color: C.teal,
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Illustrative balance',
                  style: TextStyle(color: C.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 27),
          const Text(
            'Illustrative amount (EUR)',
            style: TextStyle(
              color: C.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'This demo amount is not calculated from your points. No points-to-euro conversion or real withdrawal rate is implied.',
            style: TextStyle(color: C.muted, fontSize: 10, height: 1.5),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: InputDecoration(
              hintText: 'Enter illustrative amount',
              hintStyle: const TextStyle(color: C.muted),
              prefixText: '€ ',
              prefixStyle: const TextStyle(color: C.teal),
              filled: true,
              fillColor: C.graphite,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: C.teal),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Withdrawal method',
            style: TextStyle(
              color: C.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          methodTile('Bank transfer', Icons.account_balance),
          const SizedBox(height: 10),
          methodTile('Digital wallet', Icons.wallet_outlined),
          const SizedBox(height: 28),
          TealButton(
            title: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onTap: () {
              final value = double.tryParse(amount.text);
              if (value == null || value <= 0) {
                info(context, 'Invalid amount', 'Enter a valid amount.');
              } else {
                info(
                  context,
                  'Demo withdrawal',
                  'Selected amount: €${value.toStringAsFixed(2)} using $method. No real transaction was made.',
                );
              }
            },
          ),
          const SizedBox(height: 15),
          const Text(
            'Prototype only. The displayed EUR amount is manually entered for demonstration and is not a points conversion, exchange rate or confirmed withdrawal offer. Official eligibility, fees and methods must be confirmed with European Pay.',
            style: TextStyle(
              color: C.muted,
              fontSize: 10,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget methodTile(String title, IconData icon) {
    final active = method == title;

    return GestureDetector(
      onTap: () => setState(() => method = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: active
              ? C.teal.withValues(alpha: 0.1)
              : C.graphite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? C.teal : C.border,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: C.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: C.white),
              ),
            ),
            Icon(
              active
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: C.teal,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 4. INVITE FRIENDS
// ============================================================

class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const code = 'EUROPREMIUM';

    return PageScaffold(
      title: 'Invite Friends',
      subtitle: 'Share your European Pay experience',
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Icon(
            Icons.diversity_3_rounded,
            color: C.teal,
            size: 86,
          ),
          const SizedBox(height: 24),
          const Text(
            'Share the experience',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: C.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Invite your friends to discover European Pay.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: C.muted,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 35),
          GlassCard(
            child: Column(
              children: [
                const Text(
                  'YOUR SAMPLE INVITE CODE',
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  code,
                  style: TextStyle(
                    color: C.teal,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                TealButton(
                  title: 'Copy invite code',
                  icon: Icons.copy_rounded,
                  onTap: () {
                    Clipboard.setData(
                      const ClipboardData(text: code),
                    );
                    info(context, 'Copied', 'Invite code copied.');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Referral rewards and eligibility depend on the official programme terms.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: C.muted,
              fontSize: 10,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 5. REWARDS
// ============================================================

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Rewards',
      subtitle: 'Explore your reward collection',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCard(
            child: Row(
              children: [
                Icon(Icons.stars_rounded, color: C.teal, size: 36),
                SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2,450 POINTS',
                      style: TextStyle(
                        color: C.teal,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Illustrative reward balance',
                      style: TextStyle(
                        color: C.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'Featured rewards',
            style: TextStyle(
              color: C.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          rewardCard(
            context,
            Icons.card_giftcard_rounded,
            'Gift voucher',
            'Sample reward',
            '500 PTS',
          ),
          rewardCard(
            context,
            Icons.shopping_bag_outlined,
            'Shopping reward',
            'Sample reward',
            '750 PTS',
          ),
          rewardCard(
            context,
            Icons.workspace_premium,
            'Premium experience',
            'Sample reward',
            '1,000 PTS',
          ),
        ],
      ),
    );
  }

  Widget rewardCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    String points,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: C.teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: C.teal, size: 25),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: C.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: C.muted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    points,
                    style: const TextStyle(
                      color: C.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => info(
                context,
                'Demo reward',
                'This sample reward is not connected to a real redemption service.',
              ),
              icon: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: C.teal,
                size: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 6. REWARD PROGRAMME
// ============================================================

class RewardProgrammeScreen extends StatelessWidget {
  const RewardProgrammeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Reward Programme',
      subtitle: 'Discover the rewards experience',
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                colors: [C.deepTeal, C.graphite],
              ),
              border: Border.all(color: C.teal),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.diamond_rounded,
                  color: C.teal,
                  size: 48,
                ),
                SizedBox(height: 25),
                Text(
                  'A MORE REWARDING EXPERIENCE',
                  style: TextStyle(
                    color: C.silver,
                    letterSpacing: 1.2,
                    fontSize: 10,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Every point tells a story.',
                  style: TextStyle(
                    color: C.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Explore the possibilities of your loyalty wallet.',
                  style: TextStyle(
                    color: C.silver,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const FeatureTile(
            Icons.stars_rounded,
            'Earn points',
            'Explore ways to collect loyalty points.',
          ),
          const FeatureTile(
            Icons.redeem_rounded,
            'Redeem rewards',
            'Discover available reward options.',
          ),
          const FeatureTile(
            Icons.workspace_premium,
            'Membership benefits',
            'Explore premium membership features.',
          ),
          const SizedBox(height: 20),
          TealButton(
            title: 'Explore rewards',
            icon: Icons.arrow_forward_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RewardsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TermsScreen(),
                ),
              );
            },
            child: const Text(
              'View terms and conditions',
              style: TextStyle(color: C.teal),
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureTile(this.icon, this.title, this.description, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: GlassCard(
        child: Row(
          children: [
            Icon(icon, color: C.teal, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: C.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      color: C.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 7. TERMS AND CONDITIONS
// ============================================================

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Terms & Conditions',
      subtitle: 'Reward programme information',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TermsSection(
            '1. Programme overview',
            'The loyalty wallet interface displays reward-related information and programme features.',
          ),
          TermsSection(
            '2. Reward points',
            'Points and their displayed value in this prototype are illustrative. Actual earning and conversion rules must be provided by European Pay.',
          ),
          TermsSection(
            '3. Redemption',
            'Actual redemption availability, minimum thresholds and applicable restrictions are subject to official programme terms.',
          ),
          TermsSection(
            '4. Membership',
            'Membership levels and benefits should be determined by official programme rules.',
          ),
          TermsSection(
            '5. Withdrawals',
            'Withdrawal eligibility, supported methods, fees and processing times must be confirmed through the official service.',
          ),
          TermsSection(
            '6. Changes',
            'Programme terms may be updated by the service provider. Users should refer to official terms for current information.',
          ),
          SizedBox(height: 15),
          Text(
            'Prototype notice: This is sample explanatory content, not verified legal wording from European Pay.',
            style: TextStyle(
              color: C.teal,
              fontSize: 11,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class TermsSection extends StatelessWidget {
  final String title;
  final String description;

  const TermsSection(this.title, this.description, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: C.teal,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: C.muted,
              fontSize: 12,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PROFILE
// ============================================================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'My Profile',
      subtitle: 'Your European Pay account',
      child: Column(
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: C.graphite,
            child: Text(
              'M',
              style: TextStyle(
                color: C.teal,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Mark',
            style: TextStyle(
              color: C.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Premium wallet member',
            style: TextStyle(color: C.muted, fontSize: 12),
          ),
          const SizedBox(height: 30),
          profileItem(context, Icons.person_outline, 'Personal details'),
          profileItem(context, Icons.security, 'Security'),
          profileItem(context, Icons.notifications_none, 'Notifications'),
          profileItem(context, Icons.description_outlined, 'Terms and conditions'),
          profileItem(context, Icons.help_outline, 'Help and support'),
        ],
      ),
    );
  }

  Widget profileItem(
    BuildContext context,
    IconData icon,
    String title,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        child: GestureDetector(
          onTap: () {
            if (title == 'Terms and conditions') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TermsScreen(),
                ),
              );
            } else {
              info(context, title, 'This is a prototype screen.');
            }
          },
          child: Row(
            children: [
              Icon(icon, color: C.teal),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: C.white,
                    fontSize: 13,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: C.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ANIMATED TEAL BUTTON
// ============================================================

class TealButton extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const TealButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  State<TealButton> createState() => _TealButtonState();
}

class _TealButtonState extends State<TealButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => pressed = true),
      onTapCancel: () => setState(() => pressed = false),
      onTapUp: (_) {
        setState(() => pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 140),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF78E0CF), C.teal, C.deepTeal],
            ),
            boxShadow: [
              BoxShadow(
                color: C.teal.withValues(alpha: 0.2),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  color: Color(0xFF071B1A),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                widget.icon,
                color: const Color(0xFF071B1A),
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// INFORMATION DIALOG
// ============================================================

void info(BuildContext context, String title, String message) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: C.graphite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: C.border),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: C.teal,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: C.white,
            fontSize: 13,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: C.teal),
            ),
          ),
        ],
      );
    },
  );
}
