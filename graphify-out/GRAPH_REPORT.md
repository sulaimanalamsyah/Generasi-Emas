# Graph Report - Generasi_Emas  (2026-12-13)

## Corpus Check
- 96 files · ~106,987 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 57 file(s) not represented in the graph (top: (none) 9, .xml 8, .xcconfig 8)
- WARNING: 57 of 207 files seen (28%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 2148 nodes · 2892 edges · 98 communities (71 shown, 27 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 40 edges (avg confidence: 0.66)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `eaa794b4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- profile_page.dart
- home_patient_page.dart
- api_client.dart
- date_formatter.dart
- nurse_agg_page.dart
- notifications_page.dart
- quiz_nurse_page.dart
- login_page.dart
- dependencies
- logbook_page.dart
- routes.dart
- Win32Window
- baby_journal_page.dart
- GeneratedPluginRegistrant.swift
- storage.dart
- patient_detail_page.dart
- brainstorming_nurse_page.dart
- reference_detail_page.dart
- reset_password_page.dart
- module_detail_page.dart
- package:flutter/material.dart
- consent_pages.dart
- profile_mother_detail_page.dart
- profile_infant_detail_page.dart
- activate_page.dart
- guide_page.dart
- register_page.dart
- my_application.cc
- nurse_assign_patient_page.dart
- in_app_viewer_page.dart
- video_page.dart
- home_nurse_page.dart
- video_detail_page.dart
- package:flutter/foundation.dart
- ENICare Mobile App (`Generasi_Emas`)
- StatelessWidget
- pretest_page.dart
- posttest_page.dart
- MaterialPageRoute
- contact_researchers_page.dart
- State
- patient_shell.dart
- quiz_page.dart
- main.dart
- privacy_policy_page.dart
- modules_page.dart
- infant_analytics_dashboard_page.dart
- logbook_activity_widgets.dart
- fcm_service.dart
- common.dart
- ../routes.dart
- growth_chart.dart
- loading_overlay.dart
- wWinMain
- manifest.json
- youtube_helper.dart
- package:url_launcher/url_launcher.dart
- analysis_options.yaml
- ../widgets/common.dart
- pdf_helper.dart
- age_calculator.dart
- _PatientDetailPageState
- _TabBarHeaderDelegate
- forgot_password_page.dart
- MainActivity.kt
- app_guide_page.dart
- ApiError
- whatsapp_group_card.dart
- form_slot_utils.dart
- _KeepAliveWrapperState
- _CreateLogbookSheet
- AppVersionFooter
- modules_page.dart
- weight_formatter.dart
- _ChangePasswordSheet
- weight_formatter_test.dart
- logbook_options.dart
- LogbookPage
- ../services/api_client.dart
- _NurseAccompanimentSheet
- build
- CustomPainter
- _buildRingkasanSiKecilCard
- _AddJournalSheet
- _EditJournalSheet
- InfantAnalyticsDashboardPage

## God Nodes (most connected - your core abstractions)
1. `Routes` - 29 edges
2. `Win32Window` - 24 edges
3. `dependencies` - 20 edges
4. `ENICare Mobile App (`Generasi_Emas`)` - 15 edges
5. `MessageHandler` - 12 edges
6. `FlutterWindow` - 10 edges
7. `Create` - 10 edges
8. `WndProc` - 10 edges
9. `MessageHandler` - 9 edges
10. `build` - 9 edges

## Surprising Connections (you probably didn't know these)
- `Generasi Emas App` --uses--> `App Visual Assets`  [EXTRACTED]
  pubspec.yaml → assets/icon.png
- `Generasi Emas App` --targets--> `Multi-Platform Flutter Build`  [EXTRACTED]
  pubspec.yaml → linux/CMakeLists.txt
- `Win32Window::Win32Window()` --calls--> `Destroy`  [INFERRED]
  windows/runner/win32_window.cpp → windows/runner/win32_window.h
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `OnCreate` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.h → windows/flutter/generated_plugin_registrant.cc

## Import Cycles
- None detected.

## Communities (98 total, 27 thin omitted)

### Community 0 - "profile_page.dart"
Cohesion: 0.06
Nodes (30): _api, _applyProfilePayload, _buildPartnerContent, _buildPartnerInfoRow, _buildPartnerMenuTile, _cancelOutgoingRequest, _confirmUnlinkPartner, createState (+22 more)

### Community 1 - "home_patient_page.dart"
Cohesion: 0.05
Nodes (37): _api, assetPath, _bannerController, _bannerItems, _bannerTimer, _buildGuestWelcomeCard, _buildPendingPartnerBanner, createState (+29 more)

### Community 2 - "api_client.dart"
Cohesion: 0.02
Nodes (100): addGrowthMeasurement, addNurseReview, ApiClient, _attemptRefreshToken, base, cancelPartnerRequest, category, changePassword (+92 more)

### Community 3 - "date_formatter.dart"
Cohesion: 0.25
Nodes (6): AppDateFormatter, dateTime, fullDate, score, shortDate, tryParseLocal

### Community 4 - "nurse_agg_page.dart"
Cohesion: 0.05
Nodes (38): _api, _asString, _babyNameOf, bgColor, build, _buildBodySlivers, _buildFilterAndSearchBar, _buildMetricsHeader (+30 more)

### Community 5 - "notifications_page.dart"
Cohesion: 0.06
Nodes (32): _api, _applyNotifPayload, build, _buildEmptyState, _buildErrorCard, _buildLoadingShimmer, _buildMasterSwitchCard, _buildNotificationCard (+24 more)

### Community 6 - "quiz_nurse_page.dart"
Cohesion: 0.11
Nodes (18): _api, bgColor, build, _buildQuizCard, color, createState, desc, icon (+10 more)

### Community 7 - "login_page.dart"
Cohesion: 0.17
Nodes (10): _api, createState, dispose, _email, _goHomeByRole, _loading, _obscure, _pass (+2 more)

### Community 8 - "dependencies"
Cohesion: 0.05
Nodes (39): dependencies, chewie, connectivity_plus, cupertino_ui, firebase_core, firebase_messaging, flutter, flutter_local_notifications (+31 more)

### Community 9 - "logbook_page.dart"
Cohesion: 0.03
Nodes (73): _api, _applyLogbookPayload, _att, attended, _buildBadgeChip, _checkRole, _chip, _co (+65 more)

### Community 10 - "routes.dart"
Cohesion: 0.03
Nodes (39): activate, appGuide, babyJournal, brainstorming, consent, consentReadOnly, consentRegister, contactResearchers (+31 more)

### Community 11 - "Win32Window"
Cohesion: 0.05
Nodes (39): RegisterPlugins(), FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), MessageHandler, OnCreate, OnDestroy, project_ (+31 more)

### Community 12 - "baby_journal_page.dart"
Cohesion: 0.04
Nodes (53): _api, _applyJournalState, build, _buildEmptyState, _buildJournalCard, _buildObserverBanner, _buildPager, _checkRole (+45 more)

### Community 13 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.05
Nodes (23): Cocoa, connectivity_plus, firebase_core, firebase_messaging, Flutter, flutter_local_notifications, flutter_secure_storage_darwin, FlutterMacOS (+15 more)

### Community 14 - "storage.dart"
Cohesion: 0.04
Nodes (50): async, clearAll, clearPendingFcmRevocation, clearToken, getActivated, getBool, getCachedJson, getCookie (+42 more)

### Community 15 - "patient_detail_page.dart"
Cohesion: 0.03
Nodes (71): _api, _argsInited, build, _buildFilterChip, _buildJournalTab, _buildLogbookTab, _buildMetricTile, _buildNurseAccompanimentButton (+63 more)

### Community 16 - "brainstorming_nurse_page.dart"
Cohesion: 0.05
Nodes (37): _allResources, _api, author, BrainstormingNursePage, _BrainstormingNursePageState, build, _buildBody, _buildFilterChip (+29 more)

### Community 17 - "reference_detail_page.dart"
Cohesion: 0.04
Nodes (46): args, author, build, _buildBadge, _buildMetadataCard, _buildQuickActionsBar, _buildReaderSection, _buildReaderView (+38 more)

### Community 18 - "reset_password_page.dart"
Cohesion: 0.05
Nodes (35): build, controller, _cooldown, createState, didChangeDependencies, dispose, _doReset, focusNode (+27 more)

### Community 19 - "module_detail_page.dart"
Cohesion: 0.05
Nodes (41): args, build, _buildBadge, _buildMetadataCard, _buildQuickActionsBar, _buildReaderSection, _buildReaderView, _buildRelatedMaterialsSection (+33 more)

### Community 20 - "package:flutter/material.dart"
Cohesion: 0.17
Nodes (9): apiTimeoutSeconds, AppEnv, appName, enableFcm, environment, kApiBase, kAppName, kConsentLastUpdated (+1 more)

### Community 21 - "consent_pages.dart"
Cohesion: 0.06
Nodes (31): 2025, _agreeAndRegister, _atBottom, build, _ConsentHeader, ConsentReadOnlyPage, _ConsentReadOnlyPageState, ConsentRegisterPage (+23 more)

### Community 22 - "profile_mother_detail_page.dart"
Cohesion: 0.06
Nodes (34): _address, _age, _api, _applyProfileRes, _babyBirthDate, _babyName, _birthWeight, build (+26 more)

### Community 23 - "profile_infant_detail_page.dart"
Cohesion: 0.05
Nodes (42): _admissionLocal, _api, _applyInfantPayload, _birthDateLocal, _birthWeightCtrl, build, _buildDateRow, _buildSectionCard (+34 more)

### Community 24 - "activate_page.dart"
Cohesion: 0.09
Nodes (21): _activate, _ActivateField, build, controller, _cooldown, createState, didChangeDependencies, dispose (+13 more)

### Community 25 - "guide_page.dart"
Cohesion: 0.06
Nodes (35): build, _buildFatherSteps, _buildMotherSteps, _buildNurseSteps, category, categoryColor, categoryTextColor, createState (+27 more)

### Community 26 - "register_page.dart"
Cohesion: 0.05
Nodes (37): build, _buildGuestProfile, badgeBg, badgeFg, build, _buildInputDecoration, _buildLabel, _canSubmit (+29 more)

### Community 27 - "my_application.cc"
Cohesion: 0.10
Nodes (13): fl_register_plugins(), main(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 28 - "nurse_assign_patient_page.dart"
Cohesion: 0.09
Nodes (23): _api, _assigningId, _assignPatient, build, _buildBody, createState, _debounce, _displayInfantRaw (+15 more)

### Community 29 - "in_app_viewer_page.dart"
Cohesion: 0.07
Nodes (23): build, _c, _chewie, createState, dispose, _err, _errorMessage, InAppViewerPage (+15 more)

### Community 30 - "video_page.dart"
Cohesion: 0.09
Nodes (20): _allModules, _api, BrainstormingPage, build, _buildBody, createState, dispose, _errorMessage (+12 more)

### Community 31 - "home_nurse_page.dart"
Cohesion: 0.05
Nodes (27): build, build, _api, _bootstrap, build, createState, _displayName, HomeNursePage (+19 more)

### Community 32 - "video_detail_page.dart"
Cohesion: 0.06
Nodes (31): args, build, _controller, _copyLink, createState, _currentDescription, _currentItemId, _currentModuleTitle (+23 more)

### Community 34 - "package:flutter/foundation.dart"
Cohesion: 0.33
Nodes (3): notifier, notify, PartnerSync

### Community 35 - "ENICare Mobile App (`Generasi_Emas`)"
Cohesion: 0.10
Nodes (19): 10. Security, 11. How to Contribute?, 12. What's Next?, 13. License, 14. Acknowledgements, 15. Author, 2. Table of Contents, 3. About (+11 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.09
Nodes (21): _FilterBar, _MonthCalendar, _StreakBanner, _Shortcut, _DayCard, _DayMatrixGrid, _LogbookProgressCard, _StatusFilterBar (+13 more)

### Community 37 - "pretest_page.dart"
Cohesion: 0.07
Nodes (25): _api, _applyScoreItems, _bootstrap, build, _card, _completedSlotsCount, createState, _handleOpenForm (+17 more)

### Community 38 - "posttest_page.dart"
Cohesion: 0.10
Nodes (19): _api, _baseline, _buildStandaloneCard, createState, _getAverageScoreData, _handleOpenForm, initState, isFather (+11 more)

### Community 39 - "MaterialPageRoute"
Cohesion: 0.29
Nodes (6): _setupCustomWidgetCallbacks, _openForm, _setupCustomWidgetCallbacks, _setupCustomWidgetCallbacks, _setupCustomWidgetCallbacks, _openGroup

### Community 40 - "contact_researchers_page.dart"
Cohesion: 0.09
Nodes (19): _api, build, _call, ContactResearchersPage, _ContactResearchersPageState, _copy, createState, _fetchContacts (+11 more)

### Community 41 - "State"
Cohesion: 0.11
Nodes (24): ActivatePage, _ActivatePageState, BabyJournalPage, _BabyJournalPageState, ForgotPasswordPage, _ForgotPasswordPageState, HomePatientPage, _HomePatientPageState (+16 more)

### Community 42 - "patient_shell.dart"
Cohesion: 0.08
Nodes (19): activeIcon, build, _buildTab, createState, didChangeDependencies, go, icon, _index (+11 more)

### Community 43 - "quiz_page.dart"
Cohesion: 0.11
Nodes (15): _api, _averageScore, build, createState, _handleOpenForm, initState, _isFather, _kScoresCacheKey (+7 more)

### Community 44 - "main.dart"
Cohesion: 0.15
Nodes (5): GenerasiEmasApp, _firebaseMessagingBackgroundHandler, initializeDateFormatting, main, null

### Community 45 - "privacy_policy_page.dart"
Cohesion: 0.15
Nodes (11): build, createState, _date, _defaultPolicy, _formatDate, initState, _loadData, _loading (+3 more)

### Community 46 - "modules_page.dart"
Cohesion: 0.10
Nodes (19): _allModules, _api, build, _buildBody, createState, dispose, _errorMessage, _fetchModules (+11 more)

### Community 47 - "infant_analytics_dashboard_page.dart"
Cohesion: 0.04
Nodes (45): _activeMetric, _analyticsCacheKey, _api, build, _buildBottomActionBar, _buildClinicalDisclaimerCard, _buildClinicalStatusField, _buildDashboardContent (+37 more)

### Community 48 - "logbook_activity_widgets.dart"
Cohesion: 0.10
Nodes (16): accentColor, activities, ActivityChipsWrap, bgColor, borderColor, build, compact, entry (+8 more)

### Community 49 - "fcm_service.dart"
Cohesion: 0.07
Nodes (21): _api, _connectivitySub, disableNotifications, dispose, enableNotifications, FcmService, _firebaseMessaging, _handleNavigation (+13 more)

### Community 50 - "common.dart"
Cohesion: 0.02
Nodes (80): accent, actions, _api, badgeBg, build, buttonLabel, cancelLabel, candId (+72 more)

### Community 51 - "../routes.dart"
Cohesion: 0.20
Nodes (3): build, navigatorKey, scaffoldMessengerKey

### Community 52 - "growth_chart.dart"
Cohesion: 0.10
Nodes (19): activeMetric, birthWeightGrams, build, _buildLegendPill, _buildMetricTab, _buildPointDetailCard, createState, gestationalWeeks (+11 more)

### Community 53 - "loading_overlay.dart"
Cohesion: 0.15
Nodes (10): build, createState, dispose, _index, initState, LoadingOverlay, _LoadingOverlayState, message (+2 more)

### Community 54 - "wWinMain"
Cohesion: 0.24
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 55 - "manifest.json"
Cohesion: 0.12
Nodes (15): App Visual Assets, Firebase Integration, Multi-Platform Flutter Build, Generasi Emas App, Stunting Education Mission, background_color, description, display (+7 more)

### Community 56 - "youtube_helper.dart"
Cohesion: 0.18
Nodes (8): buildPlayerHtml, charset, class, extractVideoId, getPlayableUrl, getThumbnailUrl, name, YouTubeHelper

### Community 57 - "package:url_launcher/url_launcher.dart"
Cohesion: 0.25
Nodes (5): launchUrl, normalizeIdPhone, openWhatsApp, p, uri

### Community 58 - "analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 59 - "../widgets/common.dart"
Cohesion: 0.13
Nodes (12): build, createState, _initApp, initState, _isVersionOlder, SplashPage, _SplashPageState, createState (+4 more)

### Community 61 - "pdf_helper.dart"
Cohesion: 0.33
Nodes (5): extractGoogleDriveFileId, formatDoiUrl, getPlayablePdfUrl, isInteractiveFlipbookUrl, PdfHelper

### Community 62 - "age_calculator.dart"
Cohesion: 0.22
Nodes (8): calculate, days, formatted, InfantAge, months, monthsFraction, shortFormatted, totalDays

### Community 66 - "forgot_password_page.dart"
Cohesion: 0.17
Nodes (8): build, createState, dispose, _form, _loading, _phone, _requestOtp, _validatePhone

### Community 68 - "app_guide_page.dart"
Cohesion: 0.05
Nodes (39): _api, AppGuidePage, _AppGuidePageState, build, createState, _error, _filterChip, format (+31 more)

### Community 70 - "whatsapp_group_card.dart"
Cohesion: 0.11
Nodes (14): bubbleColor, build, cached, description, fetchWhatsAppGroupWithFallback, glyphColor, _kWaGroupCacheKey, paint (+6 more)

### Community 71 - "form_slot_utils.dart"
Cohesion: 0.05
Nodes (37): compareNaturalKey, coUrl, extractNurseQuizSlots, extractPatientQuizSlots, extractPosttestSlots, extractPretestSlots, fetchFormConfigWithCache, FormConfigSnapshot (+29 more)

### Community 76 - "modules_page.dart"
Cohesion: 0.09
Nodes (20): _allReferences, _api, build, _buildBody, createState, dispose, _errorMessage, _fetchReferences (+12 more)

### Community 77 - "weight_formatter.dart"
Cohesion: 0.40
Nodes (4): formatGrams, formatKgToGrams, parseGramsInputToKg, WeightFormatter

### Community 86 - "weight_formatter_test.dart"
Cohesion: 0.13
Nodes (3): main, main, main

### Community 87 - "logbook_options.dart"
Cohesion: 0.11
Nodes (16): acts, cached, fetchLogbookOptionsWithFallback, hasNurseAccompaniment, isLogbookMotherFilled, kDefaultMotherLogbookOptions, kDefaultNurseLogbookOptions, _kLogbookOptionsCacheKey (+8 more)

### Community 90 - "../services/api_client.dart"
Cohesion: 0.22
Nodes (6): activeMaternalGuideSlot, cached, fetchMaternalGuideWithFallback, kDefaultMaternalGuideSlots, mins, wibNow

### Community 93 - "build"
Cohesion: 0.33
Nodes (3): _buildNoInfantBanner, _buildNoStart, build

## Knowledge Gaps
- **1496 isolated node(s):** `_phoneCtrl`, `_api`, `_isLoading`, `_isCheckingStatus`, `_outgoingPending` (+1491 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1718 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **27 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Generasi Emas App` connect `manifest.json` to `dependencies`?**
  _High betweenness centrality (0.065) - this node is a cross-community bridge._
- **What connects `_phoneCtrl`, `_api`, `_isLoading` to the rest of the system?**
  _1496 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `profile_page.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.06451612903225806 - nodes in this community are weakly interconnected._
- **Why does `Firebase Integration` connect `manifest.json` to `fcm_service.dart`, `main.dart`?**
  _High betweenness centrality (0.065) - this node is a cross-community bridge._
- **Should `home_patient_page.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05 - nodes in this community are weakly interconnected._
- **Why does `dependencies` connect `dependencies` to `manifest.json`?**
  _High betweenness centrality (0.051) - this node is a cross-community bridge._
- **Should `api_client.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.019230769230769232 - nodes in this community are weakly interconnected._