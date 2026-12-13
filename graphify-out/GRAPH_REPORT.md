# Graph Report - Generasi_Emas  (2026-12-05)

## Corpus Check
- 98 files · ~105,522 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 56 file(s) not represented in the graph (top: (none) 9, .xml 8, .xcconfig 8)
- WARNING: 56 of 208 files seen (27%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 2138 nodes · 2895 edges · 101 communities (75 shown, 26 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 43 edges (avg confidence: 0.65)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `bac313a9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- profile_page.dart
- home_patient_page.dart
- api_client.dart
- Generasi Emas App
- nurse_agg_page.dart
- notifications_page.dart
- quiz_nurse_page.dart
- package:material_ui/material_ui.dart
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
- nurse_shell_4.dart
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
- _KeepAliveWrapperState
- pdf_helper.dart
- age_calculator.dart
- _PatientDetailPageState
- _TabBarHeaderDelegate
- forgot_password_page.dart
- MainActivity.kt
- father_link_page.dart
- ApiError
- whatsapp_group_card.dart
- form_slot_utils.dart
- app_guide_page.dart
- _CreateLogbookSheet
- start_page.dart
- modules_page.dart
- weight_formatter.dart
- AppVersionFooter
- weight_formatter_test.dart
- logbook_options.dart
- build
- ../services/api_client.dart
- _HomePatientPageState
- _markSingleRead
- build
- CustomPainter
- _buildRingkasanSiKecilCard
- _AddJournalSheet
- BabyJournalPage
- _EditJournalSheet
- InfantAnalyticsDashboardPage
- ProfilePage

## God Nodes (most connected - your core abstractions)
1. `Routes` - 31 edges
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

## Communities (101 total, 26 thin omitted)

### Community 0 - "profile_page.dart"
Cohesion: 0.07
Nodes (28): _api, _applyProfilePayload, _buildPartnerContent, _buildPartnerInfoRow, _buildPartnerMenuTile, _cancelOutgoingRequest, _confirmUnlinkPartner, createState (+20 more)

### Community 1 - "home_patient_page.dart"
Cohesion: 0.05
Nodes (37): _api, assetPath, _bannerController, _bannerItems, _bannerTimer, _buildGuestWelcomeCard, _buildPendingPartnerBanner, createState (+29 more)

### Community 2 - "api_client.dart"
Cohesion: 0.02
Nodes (106): addGrowthMeasurement, addNurseReview, ApiClient, _attemptRefreshToken, base, cancelPartnerRequest, category, _checkConnection (+98 more)

### Community 3 - "Generasi Emas App"
Cohesion: 0.40
Nodes (5): App Visual Assets, Firebase Integration, Multi-Platform Flutter Build, Generasi Emas App, Stunting Education Mission

### Community 4 - "nurse_agg_page.dart"
Cohesion: 0.05
Nodes (38): _api, _asString, _babyNameOf, bgColor, build, _buildBodySlivers, _buildFilterAndSearchBar, _buildMetricsHeader (+30 more)

### Community 5 - "notifications_page.dart"
Cohesion: 0.06
Nodes (31): _api, _applyNotifPayload, build, _buildEmptyState, _buildErrorCard, _buildLoadingShimmer, _buildMasterSwitchCard, _buildNotificationCard (+23 more)

### Community 6 - "quiz_nurse_page.dart"
Cohesion: 0.11
Nodes (18): _api, bgColor, build, _buildQuizCard, color, createState, desc, icon (+10 more)

### Community 7 - "package:material_ui/material_ui.dart"
Cohesion: 0.13
Nodes (13): GenerasiEmasApp, _api, createState, dispose, _email, _goHomeByRole, _loading, _obscure (+5 more)

### Community 8 - "dependencies"
Cohesion: 0.05
Nodes (39): dependencies, chewie, connectivity_plus, cupertino_ui, firebase_core, firebase_messaging, flutter, flutter_local_notifications (+31 more)

### Community 9 - "logbook_page.dart"
Cohesion: 0.03
Nodes (72): _api, _applyLogbookPayload, _att, attended, _buildBadgeChip, _checkRole, _chip, _co (+64 more)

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
Nodes (39): _openItem, _allResources, _api, author, BrainstormingNursePage, _BrainstormingNursePageState, build, _buildBody (+31 more)

### Community 17 - "reference_detail_page.dart"
Cohesion: 0.04
Nodes (46): args, author, build, _buildBadge, _buildMetadataCard, _buildQuickActionsBar, _buildReaderSection, _buildReaderView (+38 more)

### Community 18 - "reset_password_page.dart"
Cohesion: 0.05
Nodes (37): build, controller, _cooldown, createState, didChangeDependencies, dispose, _doReset, focusNode (+29 more)

### Community 19 - "module_detail_page.dart"
Cohesion: 0.05
Nodes (41): args, build, _buildBadge, _buildMetadataCard, _buildQuickActionsBar, _buildReaderSection, _buildReaderView, _buildRelatedMaterialsSection (+33 more)

### Community 20 - "package:flutter/material.dart"
Cohesion: 0.18
Nodes (8): apiTimeoutSeconds, AppEnv, appName, environment, kApiBase, kAppName, kConsentLastUpdated, kPrimary

### Community 21 - "consent_pages.dart"
Cohesion: 0.06
Nodes (31): 2025, _agreeAndRegister, _atBottom, build, _ConsentHeader, ConsentReadOnlyPage, _ConsentReadOnlyPageState, ConsentRegisterPage (+23 more)

### Community 22 - "profile_mother_detail_page.dart"
Cohesion: 0.05
Nodes (40): AppDateFormatter, dateTime, fullDate, score, shortDate, tryParseLocal, _address, _age (+32 more)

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
Cohesion: 0.06
Nodes (32): badgeBg, badgeFg, _buildInputDecoration, _buildLabel, _canSubmit, createState, dispose, _email (+24 more)

### Community 27 - "my_application.cc"
Cohesion: 0.10
Nodes (13): fl_register_plugins(), main(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 28 - "nurse_assign_patient_page.dart"
Cohesion: 0.09
Nodes (23): _api, _assigningId, _assignPatient, build, _buildBody, createState, _debounce, _displayInfantRaw (+15 more)

### Community 29 - "in_app_viewer_page.dart"
Cohesion: 0.06
Nodes (27): build, _c, _chewie, createState, dispose, _err, _errorMessage, InAppViewerPage (+19 more)

### Community 30 - "video_page.dart"
Cohesion: 0.10
Nodes (20): _allModules, _api, BrainstormingPage, build, _buildBody, createState, dispose, _errorMessage (+12 more)

### Community 31 - "home_nurse_page.dart"
Cohesion: 0.05
Nodes (28): build, build, build, _api, _bootstrap, build, createState, _displayName (+20 more)

### Community 32 - "video_detail_page.dart"
Cohesion: 0.06
Nodes (33): args, build, _controller, _copyLink, createState, _currentDescription, _currentItemId, _currentModuleTitle (+25 more)

### Community 33 - "nurse_shell_4.dart"
Cohesion: 0.14
Nodes (10): build, createState, didChangeDependencies, go, _index, initialIndex, initState, NurseShell4 (+2 more)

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
Cohesion: 0.08
Nodes (23): _api, _applyScoreItems, _bootstrap, build, _card, _completedSlotsCount, createState, _handleOpenForm (+15 more)

### Community 38 - "posttest_page.dart"
Cohesion: 0.11
Nodes (17): _api, _baseline, _buildStandaloneCard, createState, _getAverageScoreData, _handleOpenForm, initState, isFather (+9 more)

### Community 39 - "MaterialPageRoute"
Cohesion: 0.29
Nodes (6): _setupCustomWidgetCallbacks, _openForm, _setupCustomWidgetCallbacks, _setupCustomWidgetCallbacks, _setupCustomWidgetCallbacks, _openGroup

### Community 40 - "contact_researchers_page.dart"
Cohesion: 0.09
Nodes (19): _api, build, _call, ContactResearchersPage, _ContactResearchersPageState, _copy, createState, _fetchContacts (+11 more)

### Community 41 - "State"
Cohesion: 0.13
Nodes (20): ActivatePage, _ActivatePageState, AppGuidePage, _AppGuidePageState, FatherLinkPage, _FatherLinkPageState, LogbookPage, _LogbookPageState (+12 more)

### Community 42 - "patient_shell.dart"
Cohesion: 0.08
Nodes (19): activeIcon, build, _buildTab, createState, didChangeDependencies, go, icon, _index (+11 more)

### Community 43 - "quiz_page.dart"
Cohesion: 0.11
Nodes (13): _api, _averageScore, build, createState, _handleOpenForm, initState, _isFather, _kScoresCacheKey (+5 more)

### Community 44 - "main.dart"
Cohesion: 0.15
Nodes (5): _firebaseMessagingBackgroundHandler, initializeApp, initializeDateFormatting, main, null

### Community 45 - "privacy_policy_page.dart"
Cohesion: 0.14
Nodes (13): build, createState, _date, _defaultPolicy, _formatDate, initState, _loadData, _loading (+5 more)

### Community 46 - "modules_page.dart"
Cohesion: 0.10
Nodes (19): _allModules, _api, build, _buildBody, createState, dispose, _errorMessage, _fetchModules (+11 more)

### Community 47 - "infant_analytics_dashboard_page.dart"
Cohesion: 0.04
Nodes (44): _activeMetric, _analyticsCacheKey, _api, build, _buildBottomActionBar, _buildClinicalDisclaimerCard, _buildClinicalStatusField, _buildDashboardContent (+36 more)

### Community 48 - "logbook_activity_widgets.dart"
Cohesion: 0.10
Nodes (16): accentColor, activities, ActivityChipsWrap, bgColor, borderColor, build, compact, entry (+8 more)

### Community 49 - "fcm_service.dart"
Cohesion: 0.09
Nodes (15): _api, disableNotifications, enableNotifications, FcmService, _firebaseMessaging, _handleNavigation, init, _instance (+7 more)

### Community 50 - "common.dart"
Cohesion: 0.03
Nodes (63): accent, actions, badgeBg, build, buttonLabel, cancelLabel, candId, candTitle (+55 more)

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
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 56 - "youtube_helper.dart"
Cohesion: 0.18
Nodes (8): buildPlayerHtml, charset, class, extractVideoId, getPlayableUrl, getThumbnailUrl, name, YouTubeHelper

### Community 57 - "package:url_launcher/url_launcher.dart"
Cohesion: 0.25
Nodes (5): launchUrl, normalizeIdPhone, openWhatsApp, p, uri

### Community 58 - "analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 61 - "pdf_helper.dart"
Cohesion: 0.33
Nodes (5): extractGoogleDriveFileId, formatDoiUrl, getPlayablePdfUrl, isInteractiveFlipbookUrl, PdfHelper

### Community 62 - "age_calculator.dart"
Cohesion: 0.22
Nodes (8): calculate, days, formatted, InfantAge, months, monthsFraction, shortFormatted, totalDays

### Community 66 - "forgot_password_page.dart"
Cohesion: 0.17
Nodes (10): build, createState, dispose, ForgotPasswordPage, _ForgotPasswordPageState, _form, _loading, _phone (+2 more)

### Community 68 - "father_link_page.dart"
Cohesion: 0.11
Nodes (16): _api, build, _buildInputCard, _buildPendingCard, _cancelRequest, _checkInitialStatus, createState, dispose (+8 more)

### Community 70 - "whatsapp_group_card.dart"
Cohesion: 0.11
Nodes (14): bubbleColor, build, cached, description, fetchWhatsAppGroupWithFallback, glyphColor, _kWaGroupCacheKey, paint (+6 more)

### Community 71 - "form_slot_utils.dart"
Cohesion: 0.05
Nodes (37): compareNaturalKey, coUrl, extractNurseQuizSlots, extractPatientQuizSlots, extractPosttestSlots, extractPretestSlots, fetchFormConfigWithCache, FormConfigSnapshot (+29 more)

### Community 72 - "app_guide_page.dart"
Cohesion: 0.10
Nodes (17): _api, build, createState, _error, _filterChip, format, _formatOf, _GuideItemCard (+9 more)

### Community 74 - "start_page.dart"
Cohesion: 0.22
Nodes (6): createState, _enterGuestMode, initState, _lastBackPress, StartPage, _StartPageState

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

### Community 89 - "build"
Cohesion: 0.23
Nodes (5): build, _buildGuestProfile, build, build, showGuestGateDialog

### Community 90 - "../services/api_client.dart"
Cohesion: 0.13
Nodes (11): activeMaternalGuideSlot, cached, fetchMaternalGuideWithFallback, kDefaultMaternalGuideSlots, mins, wibNow, build, createState (+3 more)

### Community 91 - "_HomePatientPageState"
Cohesion: 0.40
Nodes (4): HomePatientPage, _HomePatientPageState, NurseAggPage, _NurseAggPageState

### Community 93 - "build"
Cohesion: 0.33
Nodes (3): _buildNoInfantBanner, _buildNoStart, build

## Knowledge Gaps
- **1485 isolated node(s):** `FormSlotItem`, `PosttestSlotsBundle`, `FormConfigSnapshot`, `key`, `prefix` (+1480 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1697 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **26 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Routes` connect `package:material_ui/material_ui.dart` to `profile_page.dart`, `nurse_agg_page.dart`, `notifications_page.dart`, `quiz_nurse_page.dart`, `logbook_page.dart`, `routes.dart`, `baby_journal_page.dart`, `patient_detail_page.dart`, `brainstorming_nurse_page.dart`, `reset_password_page.dart`, `consent_pages.dart`, `profile_mother_detail_page.dart`, `profile_infant_detail_page.dart`, `activate_page.dart`, `register_page.dart`, `nurse_shell_4.dart`, `pretest_page.dart`, `posttest_page.dart`, `contact_researchers_page.dart`, `patient_shell.dart`, `quiz_page.dart`, `privacy_policy_page.dart`, `modules_page.dart`, `forgot_password_page.dart`, `father_link_page.dart`, `start_page.dart`, `modules_page.dart`, `../services/api_client.dart`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **What connects `FormSlotItem`, `PosttestSlotsBundle`, `FormConfigSnapshot` to the rest of the system?**
  _1485 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `profile_page.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.06666666666666667 - nodes in this community are weakly interconnected._
- **Why does `Firebase Integration` connect `Generasi Emas App` to `fcm_service.dart`, `main.dart`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Should `home_patient_page.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05128205128205128 - nodes in this community are weakly interconnected._
- **Why does `Generasi Emas App` connect `Generasi Emas App` to `dependencies`, `manifest.json`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Should `api_client.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.01818181818181818 - nodes in this community are weakly interconnected._