import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speakora/main.dart';
import 'package:speakora/services/pronunciation_service.dart';
import 'package:speakora/state/speakora_state.dart';

void configurePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() => tester.view.resetPhysicalSize());
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home loads Speakora and opens Studio with scoring feedback',
      (tester) async {
    configurePhoneViewport(tester);
    final state = SpeakoraState(service: PronunciationService(random: Random(7)));
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state));

    expect(find.text('Speakora'), findsOneWidget);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);

    await tester.tap(find.byKey(const Key('practice-word-of-day')));
    await tester.pumpAndSettle();

    expect(find.text('Studio'), findsWidgets);

    // Start and stop recording to trigger guided scoring feedback.
    await tester.tap(find.byKey(const Key('studio-mic-btn')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('studio-mic-btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('score-card')), findsOneWidget);
    expect(find.text('Syllable breakdown'), findsOneWidget);
    expect(state.bestScores, isNotEmpty);
  });

  testWidgets('User can search and add a custom word in Library',
      (tester) async {
    configurePhoneViewport(tester);
    final state = SpeakoraState();
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Library'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Word Library'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fab-add-word')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('custom-word-input')),
      'Ser-en-dip-i-ty',
    );
    await tester.enterText(
      find.byKey(const Key('custom-respelling-input')),
      'sair-en-DIP-ih-tee',
    );
    await tester.tap(find.byKey(const Key('save-custom-word')));
    await tester.pumpAndSettle();

    expect(state.customWords, hasLength(1));
    expect(state.selectedWord.word, 'Serendipity');
    expect(find.text('Serendipity'), findsOneWidget);
  });

  testWidgets('Drills minimal pair quiz updates score and Progress renders',
      (tester) async {
    configurePhoneViewport(tester);
    final state = SpeakoraState();
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Drills'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sound Drills'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pair-option-0')));
    await tester.pumpAndSettle();

    expect(state.quizTotal, 1);
    expect(find.text('Next pair'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Progress'), findsOneWidget);
    expect(find.text('Weekly practice'), findsOneWidget);
    expect(find.text('Achievements'), findsOneWidget);
  });

  testWidgets('All tabs render cleanly on compact 320px phone without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final state = SpeakoraState(service: PronunciationService(random: Random(3)));
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Speakora'), findsOneWidget);
    expect(find.text('Word of the Day'), findsOneWidget);
    expect(find.text('Quick Navigation'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text("Today's Goal"),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text("Today's Goal"), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Practice Categories'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Practice Categories'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Learning Activities'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Learning Activities'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Toggle accent directly from Home header and navigate tabs.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Library'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Word Library'), findsOneWidget);
    expect(find.text('Beginner'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Studio'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Word 1 of'), findsOneWidget);
    await tester.tap(find.byTooltip('Next word'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Word 2 of'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous word'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Word 1 of'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Drills'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Twisters'));
    await tester.pumpAndSettle();
    expect(find.text('Twister mastery'), findsOneWidget);
    await tester.tap(find.text('IPA Guide'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Level 2 Speaker'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Splash screen shows logo, name, animation, and opens Home',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final state = SpeakoraState();
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state, showSplash: true));

    // Splash visible on initial frame.
    expect(find.byKey(const Key('speakora-splash')), findsOneWidget);
    expect(find.text('SPEAKORA'), findsOneWidget);
    expect(find.text('Master English pronunciation'), findsOneWidget);
    expect(find.text('Preparing your studio...'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Advance past splash duration and transition to Home.
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('speakora-splash')), findsNothing);
    expect(find.text('Speakora'), findsOneWidget);
    expect(find.text('Word of the Day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login validates email/password and signs in to Home',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final state = SpeakoraState();
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state, requireLogin: true));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('speakora-login')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Empty submit triggers required-field validation.
    await tester.ensureVisible(find.byKey(const Key('login-submit-btn')));
    await tester.tap(find.byKey(const Key('login-submit-btn')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(state.isLoggedIn, isFalse);

    // Invalid email + short password trigger format/length validation.
    await tester.enterText(
      find.byKey(const Key('login-email-input')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const Key('login-password-input')),
      '123',
    );
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );

    // Toggle password visibility and enter valid credentials.
    await tester.tap(find.byKey(const Key('login-toggle-password')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('login-email-input')),
      'learner@speakora.app',
    );
    await tester.enterText(
      find.byKey(const Key('login-password-input')),
      'secret123',
    );
    await tester.ensureVisible(find.byKey(const Key('login-submit-btn')));
    await tester.tap(find.byKey(const Key('login-submit-btn')));
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(state.isLoggedIn, isTrue);
    expect(state.userEmail, 'learner@speakora.app');
    expect(find.byKey(const Key('speakora-login')), findsNothing);
    expect(find.text('Speakora'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Registration validates all fields and creates local account',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final state = SpeakoraState();
    await state.load();
    await tester.pumpWidget(SpeakoraApp(state: state, requireLogin: true));
    await tester.pumpAndSettle();

    // Switch from Login to Register screen.
    await tester.ensureVisible(find.byKey(const Key('go-to-register-btn')));
    await tester.tap(find.byKey(const Key('go-to-register-btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('speakora-register')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Empty submit validates all four fields.
    await tester.ensureVisible(find.byKey(const Key('register-submit-btn')));
    await tester.tap(find.byKey(const Key('register-submit-btn')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    // Invalid values trigger specific validation messages.
    await tester.enterText(find.byKey(const Key('register-name-input')), 'A');
    await tester.enterText(
      find.byKey(const Key('register-email-input')),
      'bad-email',
    );
    await tester.enterText(
      find.byKey(const Key('register-password-input')),
      '1234',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm-input')),
      '9999',
    );
    await tester.pumpAndSettle();
    expect(find.text('Name must be at least 2 characters.'), findsOneWidget);
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match.'), findsOneWidget);

    // Valid values register user and open Home.
    await tester.enterText(
      find.byKey(const Key('register-name-input')),
      'Priya Nair',
    );
    await tester.enterText(
      find.byKey(const Key('register-email-input')),
      'priya@speakora.app',
    );
    await tester.enterText(
      find.byKey(const Key('register-password-input')),
      'speakora1',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm-input')),
      'speakora1',
    );
    await tester.ensureVisible(find.byKey(const Key('register-submit-btn')));
    await tester.tap(find.byKey(const Key('register-submit-btn')));
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(state.isLoggedIn, isTrue);
    expect(state.userName, 'Priya Nair');
    expect(state.userEmail, 'priya@speakora.app');
    expect(find.byKey(const Key('speakora-register')), findsNothing);
    expect(find.textContaining('Priya'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home daily goal adjuster, learning activities routing, and logout work',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final state = SpeakoraState();
    await state.load();
    state.register(name: 'Maya Rao', email: 'maya@speakora.app');
    await tester.pumpWidget(SpeakoraApp(state: state));
    await tester.pumpAndSettle();

    // Daily goal quick-select updates goal right on Home.
    await tester.scrollUntilVisible(
      find.byKey(const Key('home-goal-12')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-goal-12')));
    await tester.pumpAndSettle();
    expect(state.dailyGoal, 12);

    // Tapping Tongue Twisters activity opens Drills directly on Twisters tab.
    await tester.scrollUntilVisible(
      find.byKey(const Key('activity-twisters')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity-twisters')));
    await tester.pumpAndSettle();
    expect(find.text('Twister mastery'), findsOneWidget);

    // Return Home and test logout cancel + confirm flow.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('home-logout-btn')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-logout-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('logout-confirm-dialog')), findsOneWidget);

    await tester.tap(find.byKey(const Key('logout-cancel-btn')));
    await tester.pumpAndSettle();
    expect(state.isLoggedIn, isTrue);
    expect(find.text('Speakora'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-logout-btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout-confirm-btn')));
    await tester.pumpAndSettle();

    expect(state.isLoggedIn, isFalse);
    expect(find.byKey(const Key('speakora-login')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
