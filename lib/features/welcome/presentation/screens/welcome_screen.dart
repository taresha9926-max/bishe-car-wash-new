import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../../auth_roles/presentation/widgets/role_auth_dialog.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../widgets/ad_video_showcase_card.dart';
import '../widgets/customer_feedback_sheet.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback? onEnterCustomer;
  final VoidCallback? onEnterCashier;
  final VoidCallback? onEnterAdmin;

  const WelcomeScreen({
    super.key,
    this.onEnterCustomer,
    this.onEnterCashier,
    this.onEnterAdmin,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _topBarFade;
  late final Animation<double> _customerFade;
  late final Animation<Offset> _customerSlide;
  late final Animation<double> _reelsFade;
  late final Animation<Offset> _reelsSlide;
  late final Animation<double> _mapsFade;
  late final Animation<Offset> _mapsSlide;
  bool _isCustomerHovered = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _topBarFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    );

    _customerFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.15, 0.6, curve: Curves.easeIn),
    );
    _customerSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: const Interval(0.15, 0.6, curve: Curves.easeOutCubic)),
    );

    _reelsFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.35, 0.8, curve: Curves.easeIn),
    );
    _reelsSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: const Interval(0.35, 0.8, curve: Curves.easeOutCubic)),
    );

    _mapsFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );
    _mapsSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic)),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _openCashierPortal() async {
    final state = AppStateProvider.read(context);
    final auth = await RoleAuthDialog.show(context, UserRole.cashier);
    if (auth) {
      state.switchRole(UserRole.cashier);
      widget.onEnterCashier?.call();
    }
  }

  void _openManagerPortal() async {
    final state = AppStateProvider.read(context);
    final auth = await RoleAuthDialog.show(context, UserRole.manager);
    if (auth) {
      state.switchRole(UserRole.manager);
    }
  }

  void _openStorekeeperPortal() async {
    final state = AppStateProvider.read(context);
    final auth = await RoleAuthDialog.show(context, UserRole.storekeeper);
    if (auth) {
      state.switchRole(UserRole.storekeeper);
    }
  }

  void _openAccountantPortal() async {
    final state = AppStateProvider.read(context);
    final auth = await RoleAuthDialog.show(context, UserRole.accountant);
    if (auth) {
      state.switchRole(UserRole.accountant);
    }
  }

  void _openAdminPortal() async {
    final state = AppStateProvider.read(context);
    final auth = await RoleAuthDialog.show(context, UserRole.admin);
    if (auth) {
      state.switchRole(UserRole.admin);
      widget.onEnterAdmin?.call();
    }
  }

  void _openStaffLoginDialog() {
    final state = AppStateProvider.read(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.shield, color: AppColors.liquidCyanNeon, size: 22),
            const SizedBox(width: 8),
            Text(
              state.tr('staffPortals'),
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _staffPortalTile(ctx, state.tr('cashierPortal'), PhosphorIconsRegular.cashRegister, const Color(0xFF10B981), _openCashierPortal),
            _staffPortalTile(ctx, state.tr('managerPortal'), PhosphorIconsRegular.userGear, const Color(0xFF6366F1), _openManagerPortal),
            _staffPortalTile(ctx, state.tr('storekeeperPortal'), PhosphorIconsRegular.package, const Color(0xFF2DD4BF), _openStorekeeperPortal),
            _staffPortalTile(ctx, state.tr('accountantPortal'), PhosphorIconsRegular.wallet, const Color(0xFF38BDF8), _openAccountantPortal),
            _staffPortalTile(ctx, state.tr('adminPortal'), PhosphorIconsRegular.shieldCheck, const Color(0xFFF59E0B), _openAdminPortal),
          ],
        ),
      ),
    );
  }

  Widget _staffPortalTile(BuildContext dialogCtx, String title, IconData icon, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(PhosphorIconsRegular.lock, color: Colors.white38, size: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: () {
        Navigator.pop(dialogCtx);
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 14 : (isDesktop ? 48 : 24),
            vertical: isMobile ? 12 : 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top Bar: Language Selector & Staff Portals Sandwich Menu (Top Right)
                  FadeTransition(
                    opacity: _topBarFade,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left: Language Switcher Dropdown (EN, OM, AM)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: state.currentLang,
                              dropdownColor: const Color(0xFF111827),
                              icon: const Icon(PhosphorIconsRegular.globe, size: 16, color: AppColors.liquidCyanNeon),
                              items: const [
                                DropdownMenuItem(
                                  value: 'EN',
                                  child: Text('English (EN)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                                ),
                                DropdownMenuItem(
                                  value: 'OM',
                                  child: Text('Afaan Oromoo (OM)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                                ),
                                DropdownMenuItem(
                                  value: 'AM',
                                  child: Text('አማርኛ (AM)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                                ),
                              ],
                              onChanged: (lang) {
                                if (lang != null) state.setLanguage(lang);
                              },
                            ),
                          ),
                        ),

                        // Right: Discreet Staff Entrance
                        InkWell(
                          onTap: () => _openStaffLoginDialog(),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(PhosphorIconsRegular.lock, size: 14, color: Colors.white.withValues(alpha: 0.40)),
                                const SizedBox(width: 5),
                                Text(
                                  'Staff',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.45),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Customer Portal Positioned at the Top (Easily Found & Mobile-Thumb Friendly)
                  SlideTransition(
                    position: _customerSlide,
                    child: FadeTransition(
                      opacity: _customerFade,
                      child: MouseRegion(
                        onEnter: (_) => setState(() => _isCustomerHovered = true),
                        onExit: (_) => setState(() => _isCustomerHovered = false),
                        child: AnimatedScale(
                          scale: _isCustomerHovered ? 1.012 : 1.0,
                          duration: const Duration(milliseconds: 180),
                          child: InkWell(
                            onTap: () {
                              state.switchRole(UserRole.customer);
                              widget.onEnterCustomer?.call();
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: EdgeInsets.all(isMobile ? 15 : 20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF111827),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _isCustomerHovered ? AppColors.liquidCyanNeon : AppColors.cardBorder,
                                  width: _isCustomerHovered ? 2.0 : 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.liquidCyanNeon.withValues(alpha: _isCustomerHovered ? 0.35 : 0.12),
                                    blurRadius: _isCustomerHovered ? 22 : 12,
                                    offset: Offset(0, _isCustomerHovered ? 6 : 3),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: isMobile
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            AutoCareAssets.buildPhotoThumbnail(
                                              imageUrl: AutoCareAssets.welcomeHeroUrl,
                                              width: 54,
                                              height: 54,
                                              borderRadius: 14,
                                              fallbackIcon: PhosphorIconsRegular.car,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        state.tr('customerPortal'),
                                                        style: const TextStyle(
                                                          fontSize: 16.5,
                                                          fontWeight: FontWeight.w900,
                                                          color: AppColors.textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                                                          borderRadius: BorderRadius.circular(6),
                                                        ),
                                                        child: Text(
                                                          state.tr('publicAccess'),
                                                          style: const TextStyle(
                                                            fontSize: 8.5,
                                                            fontWeight: FontWeight.w900,
                                                            color: Color(0xFF2563EB),
                                                            letterSpacing: 0.4,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    state.tr('customerPortalDesc'),
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      color: AppColors.textSecondary,
                                                      height: 1.25,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            const Icon(PhosphorIconsFill.checkCircle, size: 13, color: AppColors.statusReady),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                state.tr('customerTrustPill'),
                                                style: const TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        // Full-width stacked Portal & Feedback actions on mobile
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.stretch,
                                          children: [
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton.icon(
                                                onPressed: () {
                                                  state.switchRole(UserRole.customer);
                                                  widget.onEnterCustomer?.call();
                                                },
                                                icon: const Icon(PhosphorIconsRegular.arrowRight, size: 16),
                                                label: Text(
                                                  state.tr('enterCustomerPortal'),
                                                  maxLines: 2,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.primary,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                  elevation: 0,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            SizedBox(
                                              width: double.infinity,
                                              child: _buildFeedbackTabButton(context, state, compact: false),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        // Desktop View Layout
                                        AutoCareAssets.buildPhotoThumbnail(
                                          imageUrl: AutoCareAssets.welcomeHeroUrl,
                                          width: 68,
                                          height: 68,
                                          borderRadius: 16,
                                          fallbackIcon: PhosphorIconsRegular.car,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                crossAxisAlignment: WrapCrossAlignment.center,
                                                spacing: 8,
                                                runSpacing: 4,
                                                children: [
                                                  Text(
                                                    state.tr('customerPortal'),
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w900,
                                                      color: AppColors.textPrimary,
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      state.tr('publicAccess'),
                                                      style: const TextStyle(
                                                        fontSize: 9.5,
                                                        fontWeight: FontWeight.w900,
                                                        color: Color(0xFF2563EB),
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                state.tr('customerPortalDesc'),
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: AppColors.textSecondary,
                                                  height: 1.3,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  const Icon(PhosphorIconsFill.checkCircle, size: 13, color: AppColors.statusReady),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      state.tr('customerTrustPill'),
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color: AppColors.primary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          alignment: WrapAlignment.end,
                                          children: [
                                            ElevatedButton.icon(
                                              onPressed: () {
                                                state.switchRole(UserRole.customer);
                                                widget.onEnterCustomer?.call();
                                              },
                                              icon: const Icon(PhosphorIconsRegular.arrowRight, size: 16),
                                              label: Text(
                                                state.tr('enterCustomerPortal'),
                                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primary,
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                elevation: 0,
                                              ),
                                            ),
                                            _buildFeedbackTabButton(context, state),
                                          ],
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Auto-Rolling TikTok Video Reels Carousel (100% Read-Only, Localized)
                  SlideTransition(
                    position: _reelsSlide,
                    child: FadeTransition(
                      opacity: _reelsFade,
                      child: const AdVideoShowcaseCard(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5. Clean Google Maps Bar (Coordinates & Copy Removed, Localized)
                  SlideTransition(
                    position: _mapsSlide,
                    child: FadeTransition(
                      opacity: _mapsFade,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 18, vertical: isMobile ? 12 : 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111827),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.cardBorder, width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.45),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: isMobile
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: AppColors.statusPending.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(PhosphorIconsRegular.mapPin, size: 22, color: AppColors.statusPending),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    AppConstants.stationName,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w900,
                                                      color: AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green.withValues(alpha: 0.1),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    state.tr('openBadge'),
                                                    style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Colors.green),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              state.tr('stationBishoftuLocation'),
                                              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton.icon(
                                    onPressed: () => UrlLauncherHelper.openUrl(AppConstants.googleMapsLocationUrl),
                                    icon: const Icon(PhosphorIconsRegular.navigationArrow, size: 14),
                                    label: Text(
                                      state.tr('openGoogleMaps'),
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 11),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: AppColors.statusPending.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(PhosphorIconsRegular.mapPin, size: 22, color: AppColors.statusPending),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                AppConstants.stationName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: isMobile ? 13.5 : 14.5,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                              decoration: BoxDecoration(
                                                color: Colors.green.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                state.tr('openBadge'),
                                                style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Colors.green),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          state.tr('stationBishoftuLocation'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => UrlLauncherHelper.openUrl(AppConstants.googleMapsLocationUrl),
                                    icon: const Icon(PhosphorIconsRegular.navigationArrow, size: 14),
                                    label: Text(
                                      state.tr('openGoogleMaps'),
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: isMobile ? 11.5 : 12.5),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 15, vertical: isMobile ? 10 : 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 6. Footer (Localized)
                  FadeTransition(
                    opacity: _mapsFade,
                    child: Text(
                      '© ${DateTime.now().year} BISHE Car Wash Services • ${state.tr('bishoftu')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackTabButton(BuildContext context, dynamic state, {bool compact = false}) {
    final approvedCount = (state.approvedCustomerFeedback as List).length;
    return OutlinedButton.icon(
      onPressed: () => CustomerFeedbackSheet.show(context),
      icon: const Icon(PhosphorIconsFill.star, size: 17, color: Color(0xFFD97706)),
      label: Text(
        approvedCount > 0 ? '${state.tr('feedbackTab')} ($approvedCount)' : state.tr('feedbackTab'),
        maxLines: 2,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: compact ? 12 : 13, color: const Color(0xFF92400E)),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFFEF3C7).withValues(alpha: 0.55),
        side: const BorderSide(color: Color(0xFFF59E0B), width: 1.2),
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 14, vertical: compact ? 12 : 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
