# Flutter Analysis Fix TODO

## Overall Status: 0/22 completed

### Phase 1: Core Fixes (4 steps)
- [ ] 1. Fix app_theme.dart: Add primaryBlue alias, replace all withOpacity with copyWith(alpha:)
- [ ] 2. Fix failures.dart: Add @override to props getter
- [ ] 3. Fix network_info.dart: Remove unused dart:io import
- [ ] 4. Fix exceptions.dart if needed (check Equatable)

### Phase 2: Shared Widgets (8 steps)
- [ ] 5. lib/shared/widgets/custom_button.dart: Replace primaryBlue → primaryPurple, fix withOpacity, check imports
- [ ] 6. lib/shared/widgets/custom_text_field.dart: Replace primaryBlue, fix withOpacity
- [ ] 7. lib/shared/widgets/error_widget.dart: Replace primaryBlue, fix withOpacity
- [ ] 8. lib/shared/widgets/loading_widget.dart: Replace primaryBlue, fix const issues
- [ ] 9. lib/shared/widgets/category_chip.dart: Remove unused import, fix withOpacity
- [ ] 10. lib/shared/widgets/service_card.dart: Replace primaryBlue if present
- [ ] 11. lib/shared/widgets/custom_button.dart: VoiceButton uses accentOrange (good)
- [ ] 12. Other shared widgets if search finds more

### Phase 3: Auth Pages (3 steps)
- [ ] 13. login_page.dart: Remove unused user.dart import, replace primaryBlue, fix withOpacity
- [ ] 14. register_page.dart: Replace primaryBlue
- [ ] 15. role_selection_page.dart: Remove unused imports (provider, custom_button, auth_provider), replace primaryBlue

### Phase 4: Other Features (4 steps)
- [ ] 16. home_page.dart: Replace primaryBlue
- [ ] 17. verification_page.dart: Replace primaryBlue, fix const issues
- [ ] 18. voice_booking_page.dart: Replace primaryBlue, remove unused loading_widget import & _reset method, fix withOpacity
- [ ] 19. health_dashboard_page.dart: Replace primaryBlue

### Phase 5: Root & Test (3 steps)
- [ ] 20. main.dart: Remove unused role_selection import
- [ ] 21. test/widget_test.dart: Fix MyApp → current app class name
- [ ] 22. Run `flutter analyze` → Verify 0 issues

### Final
- [ ] Update this TODO with completions
- [ ] `attempt_completion`

**Next step: 1. app_theme.dart**
