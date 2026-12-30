# Graph Report - Generasi_Emas  (2026-12-28)

## Corpus Check
- 79 files · ~107,640 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 34 file(s) not represented in the graph (top: .xml 8, (none) 6, .plist 4)
- WARNING: 34 of 149 files seen (23%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 2180 nodes · 2861 edges · 133 communities (70 shown, 63 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 21 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7dfb38ac`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- profile_page.dart
- home_patient_page.dart
- api_client.dart
- offline_media_service.dart
- nurse_agg_page.dart
- notifications_page.dart
- quiz_nurse_page.dart
- login_page.dart
- dependencies
- logbook_page.dart
- routes.dart
- baby_journal_page.dart
- .application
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
- offline_download_bar.dart
- contact_researchers_page.dart
- State
- patient_shell.dart
- quiz_page.dart
- main.dart
- privacy_policy_page.dart
- document_webview_reader.dart
- infant_analytics_dashboard_page.dart
- logbook_activity_widgets.dart
- fcm_service.dart
- common.dart
- ../routes.dart
- growth_chart.dart
- journal_filter_widgets.dart
- Generasi Emas App
- youtube_helper.dart
- package:material_ui/material_ui.dart
- analysis_options.yaml
- ../core/storage.dart
- evaluation_reference_page.dart
- pdf_helper.dart
- age_calculator.dart
- _PatientDetailPageState
- _TabBarHeaderDelegate
- forgot_password_page.dart
- MainActivity.kt
- father_link_page.dart
- ApiError
- start_page.dart
- form_slot_utils.dart
- _KeepAliveWrapperState
- devtools_options.yaml
- build
- modules_page.dart
- weight_formatter.dart
- _HomePatientPageState
- weight_formatter_test.dart
- logbook_options.dart
- BabyJournalPage
- ../services/api_client.dart
- _ExpandableGuideStepCard
- GuidePage
- build
- CustomPainter
- _buildRingkasanSiKecilCard
- _markSingleRead
- _EditJournalSheet
- InfantAnalyticsDashboardPage

## God Nodes (most connected - your core abstractions)
1. `Routes` - 29 edges
2. `dependencies` - 22 edges
3. `ENICare Mobile App (`Generasi_Emas`)` - 15 edges
4. `build` - 7 edges
5. `build` - 6 edges
6. `build` - 5 edges
7. `_buildGuestProfile` - 5 edges
8. `GenerasiEmasApp` - 4 edges
9. `build` - 4 edges
10. `_HomePatientPageState` - 4 edges

## Surprising Connections (you probably didn't know these)
- `Generasi Emas App` --uses--> `App Visual Assets`  [EXTRACTED]
  pubspec.yaml → assets/icon.png
- `GenerasiEmasApp` --uses--> `Routes`  [EXTRACTED]
  lib/app.dart → lib/routes.dart

## Import Cycles
- None detected.

## Communities (133 total, 63 thin omitted)

### Community 0 - "profile_page.dart"
Cohesion: 0.07
Nodes (28): _api, _applyProfilePayload, _buildPartnerContent, _buildPartnerInfoRow, _buildPartnerMenuTile, _cancelOutgoingRequest, _confirmUnlinkPartner, createState (+20 more)

### Community 1 - "home_patient_page.dart"
Cohesion: 0.05
Nodes (37): _api, assetPath, _bannerController, _bannerItems, _bannerTimer, _buildGuestWelcomeCard, _buildPendingPartnerBanner, createState (+29 more)

### Community 2 - "api_client.dart"
Cohesion: 0.02
Nodes (87): addGrowthMeasurement, addNurseReview, ApiClient, _attemptRefreshToken, base, cancelPartnerRequest, changePassword, _checkConnection (+79 more)

### Community 3 - "offline_media_service.dart"
Cohesion: 0.07
Nodes (23): buildKey, bytes, deleteDownload, downloadMedia, _extractDriveConfirmUri, formatBytes, fromJson, getEntry (+15 more)

### Community 4 - "nurse_agg_page.dart"
Cohesion: 0.05
Nodes (40): _api, _asString, _babyNameOf, bgColor, build, _buildBodySlivers, _buildFilterAndSearchBar, _buildMetricsHeader (+32 more)

### Community 5 - "notifications_page.dart"
Cohesion: 0.06
Nodes (31): _api, _applyNotifPayload, build, _buildEmptyState, _buildErrorCard, _buildLoadingShimmer, _buildMasterSwitchCard, _buildNotificationCard (+23 more)

### Community 6 - "quiz_nurse_page.dart"
Cohesion: 0.05
Nodes (35): _api, bgColor, build, _buildQuizCard, color, createState, desc, icon (+27 more)

### Community 7 - "login_page.dart"
Cohesion: 0.15
Nodes (12): GenerasiEmasApp, _api, createState, dispose, _email, _goHomeByRole, _loading, _obscure (+4 more)

### Community 8 - "dependencies"
Cohesion: 0.05
Nodes (41): dependencies, chewie, connectivity_plus, cupertino_ui, firebase_core, firebase_messaging, flutter, flutter_local_notifications (+33 more)

### Community 9 - "logbook_page.dart"
Cohesion: 0.03
Nodes (73): _api, _applyLogbookPayload, _att, attended, _buildBadgeChip, _checkRole, _chip, _co (+65 more)

### Community 10 - "routes.dart"
Cohesion: 0.03
Nodes (39): activate, appGuide, babyJournal, brainstorming, consent, consentReadOnly, consentRegister, contactResearchers (+31 more)

### Community 12 - "baby_journal_page.dart"
Cohesion: 0.04
Nodes (53): _activeDate, _api, _applyJournalState, build, _buildDailyJournalDetailCard, _buildDailyJournalNavigator, _buildEmptyState, _buildJournalCard (+45 more)

### Community 13 - ".application"
Cohesion: 0.15
Nodes (5): Flutter, AppDelegate, RunnerTests, UIKit, XCTest

### Community 14 - "storage.dart"
Cohesion: 0.03
Nodes (54): async, clearAll, clearFcmDeviceId, clearPendingFcmRevocation, clearToken, getActivated, getBool, getCachedJson (+46 more)

### Community 15 - "patient_detail_page.dart"
Cohesion: 0.03
Nodes (77): _api, _argsInited, build, _buildFilterChip, _buildJournalTab, _buildLogbookTab, _buildMetricTile, _buildNurseAccompanimentButton (+69 more)

### Community 16 - "brainstorming_nurse_page.dart"
Cohesion: 0.05
Nodes (39): _openItem, _allResources, _api, author, BrainstormingNursePage, _BrainstormingNursePageState, build, _buildBody (+31 more)

### Community 17 - "reference_detail_page.dart"
Cohesion: 0.04
Nodes (47): args, author, build, _buildBadge, _buildMetadataCard, _buildQuickActionsBar, _buildReaderSection, _buildReaderView (+39 more)

### Community 18 - "reset_password_page.dart"
Cohesion: 0.05
Nodes (37): build, controller, _cooldown, createState, didChangeDependencies, dispose, _doReset, focusNode (+29 more)

### Community 19 - "module_detail_page.dart"
Cohesion: 0.05
Nodes (42): args, build, _buildBadge, _buildMetadataCard, _buildQuickActionsBar, _buildReaderSection, _buildReaderView, _buildRelatedMaterialsSection (+34 more)

### Community 20 - "package:flutter/material.dart"
Cohesion: 0.15
Nodes (10): apiTimeoutSeconds, AppEnv, appName, enableFcm, enablePasswordResetOtp, environment, kApiBase, kAppName (+2 more)

### Community 21 - "consent_pages.dart"
Cohesion: 0.06
Nodes (32): 2025, _agreeAndRegister, _atBottom, build, _ConsentHeader, ConsentReadOnlyPage, _ConsentReadOnlyPageState, ConsentRegisterPage (+24 more)

### Community 22 - "profile_mother_detail_page.dart"
Cohesion: 0.06
Nodes (34): _address, _age, _api, _applyProfileRes, _babyBirthDate, _babyName, _birthWeight, build (+26 more)

### Community 23 - "profile_infant_detail_page.dart"
Cohesion: 0.05
Nodes (42): _admissionLocal, _api, _applyInfantPayload, _birthDateLocal, _birthWeightCtrl, build, _buildDateRow, _buildSectionCard (+34 more)

### Community 24 - "activate_page.dart"
Cohesion: 0.08
Nodes (23): _activate, _ActivateField, ActivatePage, _ActivatePageState, build, controller, _cooldown, createState (+15 more)

### Community 25 - "guide_page.dart"
Cohesion: 0.06
Nodes (31): build, _buildFatherSteps, _buildMotherSteps, _buildNurseSteps, category, categoryColor, categoryTextColor, createState (+23 more)

### Community 26 - "register_page.dart"
Cohesion: 0.05
Nodes (37): build, _buildGuestProfile, badgeBg, badgeFg, build, _buildInputDecoration, _buildLabel, _canSubmit (+29 more)

### Community 28 - "nurse_assign_patient_page.dart"
Cohesion: 0.08
Nodes (23): _api, _assigningId, _assignPatient, build, _buildBody, createState, _debounce, _displayInfantRaw (+15 more)

### Community 29 - "in_app_viewer_page.dart"
Cohesion: 0.08
Nodes (20): build, _c, _chewie, createState, dispose, _err, _errorMessage, _init (+12 more)

### Community 30 - "video_page.dart"
Cohesion: 0.05
Nodes (39): _api, AppGuidePage, _AppGuidePageState, build, createState, _error, _filterChip, format (+31 more)

### Community 31 - "home_nurse_page.dart"
Cohesion: 0.04
Nodes (34): AppDateFormatter, dateTime, fullDate, score, shortDate, tryParseLocal, build, build (+26 more)

### Community 32 - "video_detail_page.dart"
Cohesion: 0.05
Nodes (37): args, build, _controller, _copyLink, createState, _currentDescription, _currentDownloadUrl, _currentItemId (+29 more)

### Community 34 - "package:flutter/foundation.dart"
Cohesion: 0.33
Nodes (3): notifier, notify, PartnerSync

### Community 35 - "ENICare Mobile App (`Generasi_Emas`)"
Cohesion: 0.10
Nodes (19): 10. Security, 11. How to Contribute?, 12. What's Next?, 13. License, 14. Acknowledgements, 15. Author, 2. Table of Contents, 3. About (+11 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.09
Nodes (21): _StreakBanner, _Shortcut, _DayCard, _DayMatrixGrid, _LogbookProgressCard, _StatusFilterBar, _FilterSegmentChip, _GridActionButton (+13 more)

### Community 37 - "pretest_page.dart"
Cohesion: 0.08
Nodes (23): _api, _applyScoreItems, _bootstrap, build, _card, _completedSlotsCount, createState, _handleOpenForm (+15 more)

### Community 38 - "posttest_page.dart"
Cohesion: 0.10
Nodes (19): _api, _baseline, _buildStandaloneCard, createState, _getAverageScoreData, _handleOpenForm, initState, isFather (+11 more)

### Community 39 - "offline_download_bar.dart"
Cohesion: 0.08
Nodes (22): OfflineMediaEntry, build, _checking, _checkStatus, _confirmDelete, createState, didUpdateWidget, _downloading (+14 more)

### Community 40 - "contact_researchers_page.dart"
Cohesion: 0.09
Nodes (19): _api, build, _call, ContactResearchersPage, _ContactResearchersPageState, _copy, createState, _fetchContacts (+11 more)

### Community 41 - "State"
Cohesion: 0.09
Nodes (32): _AddJournalSheet, _AddJournalSheetState, _CreateLogbookSheet, _CreateLogbookSheetState, LogbookPage, _LogbookPageState, LoginPage, _LoginPageState (+24 more)

### Community 42 - "patient_shell.dart"
Cohesion: 0.09
Nodes (17): activeIcon, build, _buildTab, createState, didChangeDependencies, go, icon, _index (+9 more)

### Community 43 - "quiz_page.dart"
Cohesion: 0.12
Nodes (13): _api, _averageScore, build, createState, _handleOpenForm, initState, _isFather, _kScoresCacheKey (+5 more)

### Community 44 - "main.dart"
Cohesion: 0.17
Nodes (4): _firebaseMessagingBackgroundHandler, initializeDateFormatting, main, null

### Community 45 - "privacy_policy_page.dart"
Cohesion: 0.14
Nodes (13): build, createState, _date, _defaultPolicy, _formatDate, initState, _loadData, _loading (+5 more)

### Community 46 - "document_webview_reader.dart"
Cohesion: 0.07
Nodes (20): allowDoi, androidController, build, color, configureAndroidWebView, controller, cookieManager, createDocumentWebViewController (+12 more)

### Community 47 - "infant_analytics_dashboard_page.dart"
Cohesion: 0.04
Nodes (45): _activeMetric, _analyticsCacheKey, _api, build, _buildBottomActionBar, _buildClinicalDisclaimerCard, _buildClinicalStatusField, _buildDashboardContent (+37 more)

### Community 48 - "logbook_activity_widgets.dart"
Cohesion: 0.10
Nodes (16): accentColor, activities, ActivityChipsWrap, bgColor, borderColor, build, compact, entry (+8 more)

### Community 49 - "fcm_service.dart"
Cohesion: 0.06
Nodes (22): _api, _connectivitySub, disableNotifications, dispose, enableNotifications, FcmService, _firebaseMessaging, _handleNavigation (+14 more)

### Community 50 - "common.dart"
Cohesion: 0.02
Nodes (86): accent, actions, _api, badgeBg, barrierDismissible, build, buttonLabel, cancelLabel (+78 more)

### Community 51 - "../routes.dart"
Cohesion: 0.20
Nodes (3): build, navigatorKey, scaffoldMessengerKey

### Community 52 - "growth_chart.dart"
Cohesion: 0.10
Nodes (19): activeMetric, birthWeightGrams, build, _buildLegendPill, _buildMetricTab, _buildPointDetailCard, createState, gestationalWeeks (+11 more)

### Community 53 - "journal_filter_widgets.dart"
Cohesion: 0.08
Nodes (22): availableYears, build, _buildToggleButton, dimUnmarkedDates, filterMonth, filterYear, focusedMonth, hasAppliedMonthYearFilter (+14 more)

### Community 55 - "Generasi Emas App"
Cohesion: 0.50
Nodes (4): App Visual Assets, Firebase Integration, Generasi Emas App, Stunting Education Mission

### Community 56 - "youtube_helper.dart"
Cohesion: 0.18
Nodes (8): buildPlayerHtml, charset, class, extractVideoId, getPlayableUrl, getThumbnailUrl, name, YouTubeHelper

### Community 57 - "package:material_ui/material_ui.dart"
Cohesion: 0.25
Nodes (5): launchWhatsAppWithFallback, normalizeIdPhone, p, true, uri

### Community 58 - "analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 59 - "../core/storage.dart"
Cohesion: 0.22
Nodes (5): build, createState, _initApp, initState, _isVersionOlder

### Community 60 - "evaluation_reference_page.dart"
Cohesion: 0.15
Nodes (12): assetPath, createState, EvaluationReferencePage, _EvaluationReferencePageState, _FolderItemCard, initState, _isGuest, _loadRole (+4 more)

### Community 61 - "pdf_helper.dart"
Cohesion: 0.22
Nodes (8): extractGoogleDriveFileId, formatDoiUrl, getDirectDownloadUrl, getPlayablePdfUrl, isInteractiveFlipbookUrl, onlineOnlySourceLabel, PdfHelper, resolveEffectiveDownloadUrl

### Community 62 - "age_calculator.dart"
Cohesion: 0.22
Nodes (8): calculate, days, formatted, InfantAge, months, monthsFraction, shortFormatted, totalDays

### Community 66 - "forgot_password_page.dart"
Cohesion: 0.09
Nodes (19): _accountHint, build, _buildOtpCard, _contactAdminViaWa, _contacts, _contactsError, createState, dispose (+11 more)

### Community 68 - "father_link_page.dart"
Cohesion: 0.11
Nodes (18): _api, build, _buildInputCard, _buildPendingCard, _cancelRequest, _checkInitialStatus, createState, dispose (+10 more)

### Community 70 - "start_page.dart"
Cohesion: 0.22
Nodes (6): createState, _enterGuestMode, initState, _lastBackPress, StartPage, _StartPageState

### Community 71 - "form_slot_utils.dart"
Cohesion: 0.05
Nodes (37): compareNaturalKey, coUrl, extractNurseQuizSlots, extractPatientQuizSlots, extractPosttestSlots, extractPretestSlots, fetchFormConfigWithCache, FormConfigSnapshot (+29 more)

### Community 73 - "devtools_options.yaml"
Cohesion: 0.33
Nodes (5): description, documentation, extensions, provider, shared_preferences

### Community 76 - "modules_page.dart"
Cohesion: 0.05
Nodes (39): _allModules, _api, build, _buildBody, createState, dispose, _errorMessage, _fetchModules (+31 more)

### Community 77 - "weight_formatter.dart"
Cohesion: 0.40
Nodes (4): formatGrams, formatKgToGrams, parseGramsInputToKg, WeightFormatter

### Community 86 - "weight_formatter_test.dart"
Cohesion: 0.12
Nodes (3): main, main, main

### Community 87 - "logbook_options.dart"
Cohesion: 0.11
Nodes (16): acts, cached, fetchLogbookOptionsWithFallback, hasNurseAccompaniment, isLogbookMotherFilled, kDefaultMotherLogbookOptions, kDefaultNurseLogbookOptions, _kLogbookOptionsCacheKey (+8 more)

### Community 90 - "../services/api_client.dart"
Cohesion: 0.20
Nodes (6): activeMaternalGuideSlot, cached, fetchMaternalGuideWithFallback, kDefaultMaternalGuideSlots, mins, wibNow

### Community 93 - "build"
Cohesion: 0.29
Nodes (4): _buildNoInfantBanner, _buildContactAdminCard, _buildNoStart, build

## Knowledge Gaps
- **1580 isolated node(s):** `XCTest`, `navigatorKey`, `scaffoldMessengerKey`, `build`, `InfantAge` (+1575 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1810 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **63 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Routes` connect `login_page.dart` to `profile_page.dart`, `nurse_agg_page.dart`, `notifications_page.dart`, `quiz_nurse_page.dart`, `logbook_page.dart`, `routes.dart`, `baby_journal_page.dart`, `patient_detail_page.dart`, `brainstorming_nurse_page.dart`, `reset_password_page.dart`, `consent_pages.dart`, `profile_mother_detail_page.dart`, `profile_infant_detail_page.dart`, `activate_page.dart`, `register_page.dart`, `pretest_page.dart`, `posttest_page.dart`, `contact_researchers_page.dart`, `patient_shell.dart`, `quiz_page.dart`, `privacy_policy_page.dart`, `../core/storage.dart`, `forgot_password_page.dart`, `father_link_page.dart`, `start_page.dart`, `modules_page.dart`?**
  _High betweenness centrality (0.042) - this node is a cross-community bridge._
- **What connects `XCTest`, `navigatorKey`, `scaffoldMessengerKey` to the rest of the system?**
  _1580 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `profile_page.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.06666666666666667 - nodes in this community are weakly interconnected._
- **Why does `Firebase Integration` connect `Generasi Emas App` to `fcm_service.dart`, `main.dart`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **Should `home_patient_page.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05 - nodes in this community are weakly interconnected._
- **Why does `Generasi Emas App` connect `Generasi Emas App` to `dependencies`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **Should `api_client.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.022222222222222223 - nodes in this community are weakly interconnected._