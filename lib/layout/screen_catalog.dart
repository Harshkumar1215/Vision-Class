import 'screen_spec.dart';

ScreenSpec s(
  String id,
  String route,
  String title,
  List<LayoutBlock> blocks, {
  String? next,
  String? label,
}) => ScreenSpec(
  id: id,
  route: route,
  title: title,
  blocks: blocks,
  nextRoute: next,
  nextLabel: label,
);

final studentScreens = <ScreenSpec>[
  s('ST-01', '/student/splash', 'Splash Screen', [
    textBlock('Logo\nVISION CLASS\nLearn. Practice. Compete. Achieve.'),
    listBlock('Initialization', [
      'Authentication',
      'Local database',
      'Saved class',
      'Content version',
    ]),
  ], next: '/student/welcome'),
  s(
    'ST-02',
    '/student/welcome',
    'Welcome Screen',
    [
      textBlock(
        'Educational illustration placeholder\nYour Future Starts Here',
      ),
      actions('Access', ['Get Started', 'Login', 'Teacher Login']),
    ],
    next: '/student/register',
    label: 'Get Started',
  ),
  s(
    'ST-03',
    '/student/login',
    'Student Login',
    [
      fields('Login details', ['Email address', 'Password']),
      actions('', ['Forgot Password', 'Login', 'Register']),
    ],
    next: '/student/home',
    label: 'Login',
  ),
  s(
    'ST-04',
    '/student/register',
    'Student Registration',
    [
      fields('Create account', [
        'Full name',
        'Email address',
        'Password',
        'Confirm password',
      ]),
      toggles('Consent', ['Accept Terms and Privacy Policy']),
    ],
    next: '/student/verify-email',
    label: 'Create Account',
  ),
  s('ST-05', '/student/verify-email', 'Email Verification', [
    textBlock('Registered email\nVerification instructions'),
    actions('', ['Check Verification Status', 'Resend Verification Email']),
  ], next: '/student/class-selection'),
  s('ST-06', '/student/forgot-password', 'Forgot Password', [
    fields('Reset password', ['Email address']),
    actions('', ['Send Reset Link']),
  ]),
  s('ST-07', '/student/class-selection', 'Class Selection', [
    gridBlock('Choose your class', ['Class 8', 'Class 9', 'Class 10']),
  ], next: '/student/home'),
  s(
    'ST-08',
    '/student/home',
    'Home Dashboard',
    [
      textBlock('Greeting\nSelected class · Bihar Board'),
      actions('Learning banner', ['Start Learning', 'Join Test']),
      stats('Summary', ['Questions Practiced', 'Accuracy', 'Completed Sets']),
      listBlock('Continue learning', ['Subject · Chapter · Set · Progress']),
      gridBlock('Your subjects', [
        'Mathematics',
        'Science',
        'Social Science',
        'Hindi',
        'English',
        'Sanskrit',
      ]),
      listBlock('Bottom navigation', [
        'Home',
        'Practice',
        'Test',
        'Progress',
        'Profile',
      ]),
    ],
    next: '/student/subjects',
    label: 'Browse Subjects',
  ),
  s('ST-09', '/student/subjects', 'All Subjects', [
    fields('Search', ['Search subjects']),
    gridBlock('Subjects', [
      'Mathematics',
      'Science',
      'Social Science',
      'Hindi',
      'English',
      'Sanskrit',
    ]),
  ], next: '/student/subject-details'),
  s('ST-10', '/student/subject-details', 'Subject Details', [
    textBlock('Subject name\nChapter count · Total MCQs'),
    actions('Practice modes', [
      'Chapter-wise Practice',
      'Full Subject Practice',
    ]),
    listBlock('Chapters', ['Chapter · MCQs · Progress']),
  ], next: '/student/chapters'),
  s('ST-11', '/student/chapters', 'Chapter Listing', [
    fields('Search', ['Search chapters']),
    tabs('Filter', ['All', 'Completed', 'In Progress', 'Not Started']),
    listBlock('Chapters', ['Number · Chapter · MCQs · Completed sets']),
  ], next: '/student/chapter-sets'),
  s('ST-12', '/student/chapter-sets', 'Chapter Practice Sets', [
    stats('Progress', ['Completion', 'Completed Sets', 'Attempted Questions']),
    gridBlock(
      'Practice sets',
      List.generate(10, (i) => 'Set ${i + 1} · 50 MCQs'),
    ),
  ], next: '/student/practice-instructions'),
  s('ST-13', '/student/subject-sets', 'Subject Practice Sets', [
    stats('Preparation', ['50 Sets', '100 Questions', 'Completion']),
    gridBlock('Sets', List.generate(50, (i) => 'Set ${i + 1}')),
  ], next: '/student/practice-instructions'),
  s(
    'ST-14',
    '/student/practice-instructions',
    'Practice Instructions',
    [
      textBlock('Subject · Chapter · Set · Total Questions'),
      listBlock('Instructions', [
        'Untimed',
        'Instant feedback',
        'Explanations',
        'Resume supported',
      ]),
    ],
    next: '/student/practice',
    label: 'Start Practice',
  ),
  s(
    'ST-15',
    '/student/practice',
    'MCQ Practice',
    [
      textBlock('Question 01 of 50\nQuestion / diagram'),
      listBlock('Options', [
        'A. Option',
        'B. Option',
        'C. Option',
        'D. Option',
      ]),
      textBlock('Feedback and explanation'),
      actions('Navigation', ['Previous', 'Bookmark', 'Navigator', 'Next']),
    ],
    next: '/student/practice-result',
    label: 'Finish Practice',
  ),
  s('ST-16', '/student/practice-navigator', 'Practice Question Navigator', [
    stats('Status', ['Correct', 'Incorrect', 'Unanswered', 'Bookmarked']),
    gridBlock('Questions', List.generate(50, (i) => '${i + 1}')),
  ]),
  s('ST-17', '/student/practice-exit', 'Practice Exit Confirmation', [
    textBlock('Leave Practice?\nProgress will be saved.'),
    actions('', ['Continue Practice', 'Save & Exit']),
  ]),
  s(
    'ST-18',
    '/student/practice-result',
    'Practice Result',
    [
      textBlock('Performance message\nScore · Percentage'),
      stats('Result', ['Correct', 'Incorrect', 'Skipped', 'Time']),
      actions('', [
        'Review Answers',
        'Practice Incorrect',
        'Retry Set',
        'Next Set',
      ]),
    ],
    next: '/student/practice-review',
    label: 'Review Answers',
  ),
  s('ST-19', '/student/practice-review', 'Practice Answer Review', [
    tabs('Filter', ['All', 'Correct', 'Incorrect', 'Skipped']),
    listBlock('Questions', [
      'Question · Selected answer · Correct answer · Explanation',
    ]),
  ]),
  s('ST-20', '/student/incorrect-practice', 'Incorrect Question Practice', [
    stats('Weak areas', [
      'All Incorrect',
      'Mathematics',
      'Science',
      'Languages',
    ]),
    actions('', ['Select Subject', 'Select Chapter', 'Start Practice']),
  ]),
  s('ST-21', '/student/bookmarks', 'Bookmarked Questions', [
    fields('Filters', ['Search', 'Class', 'Subject', 'Chapter']),
    listBlock('Saved questions', ['Question · Subject · Chapter · Remove']),
    actions('', ['Start Selected Practice']),
  ]),
  s('ST-22', '/student/progress', 'Progress Dashboard', [
    stats('Overall', ['Accuracy', 'Questions', 'Completed Sets', 'Streak']),
    tabs('Period', ['Weekly', 'Monthly', 'Overall']),
    textBlock('Performance graph placeholder'),
    listBlock('Subjects', ['Subject · Accuracy · Completion']),
  ]),
  s('ST-23', '/student/subject-performance', 'Subject Performance', [
    stats('Summary', ['Attempts', 'Accuracy', 'Completed Sets']),
    listBlock('Chapters', ['Chapter · Attempts · Correct · Accuracy · Status']),
  ]),
  s('ST-24', '/student/practice-history', 'Practice History', [
    fields('Filters', ['Date', 'Class', 'Subject', 'Practice type']),
    listBlock('Attempts', [
      'Date · Subject · Chapter · Set · Score · Duration',
    ]),
  ]),
  s('ST-25', '/student/exam-history', 'Examination History', [
    listBlock('Examinations', ['Test · Date · Score · Rank · Result status']),
  ]),
  s(
    'ST-26',
    '/student/exams',
    'Available Examinations',
    [
      textBlock('Ready to Test Your Knowledge?'),
      listBlock('Tests', ['Name · Class · Duration · Status']),
      actions('', ['Enter Test Code']),
    ],
    next: '/student/test-code',
    label: 'Enter Test Code',
  ),
  s('ST-27', '/student/test-code', 'Test Code Entry', [
    fields('Join examination', ['Examination code']),
    actions('', ['Verify & Join']),
  ], next: '/student/exam-details'),
  s(
    'ST-28',
    '/student/exam-details',
    'Examination Details',
    [
      textBlock('Name · Teacher · Class'),
      stats('Summary', ['Questions', 'Marks', 'Duration', 'Attempts']),
      listBlock('Rules', [
        'Subjects',
        'Negative marking',
        'Result publication',
      ]),
    ],
    next: '/student/exam-instructions',
    label: 'Read Instructions',
  ),
  s(
    'ST-29',
    '/student/exam-instructions',
    'Examination Instructions',
    [
      listBlock('Before You Begin', [
        'Timer continues',
        'Answers editable before deadline',
        'Answers hidden',
        'Submission final',
      ]),
      toggles('Agreement', ['I have read the instructions']),
    ],
    next: '/student/live-exam',
    label: 'Start Examination',
  ),
  s(
    'ST-30',
    '/student/live-exam',
    'Live Examination',
    [
      stats('Header', ['Question 18 / 100', 'Timer', 'Marks', 'Sync']),
      textBlock('Question / diagram'),
      listBlock('Options', [
        'A. Option',
        'B. Option',
        'C. Option',
        'D. Option',
      ]),
      actions('Controls', [
        'Review',
        'Clear',
        'Previous',
        'Navigator',
        'Save & Next',
      ]),
    ],
    next: '/student/submission-confirmation',
    label: 'Submit Test',
  ),
  s('ST-31', '/student/exam-navigator', 'Examination Question Navigator', [
    stats('Counts', ['Answered', 'Unanswered', 'Review', 'Not Visited']),
    gridBlock('Questions', List.generate(100, (i) => '${i + 1}')),
  ]),
  s(
    'ST-32',
    '/student/submission-confirmation',
    'Submission Confirmation',
    [
      stats('Attempt', ['Total', 'Answered', 'Unanswered', 'Review', 'Time']),
      textBlock('Submission cannot be reversed.'),
      actions('', ['Continue Examination', 'Final Submit']),
    ],
    next: '/student/submission-success',
    label: 'Final Submit',
  ),
  s('ST-33', '/student/submission-success', 'Submission Success', [
    textBlock('Examination Submitted Successfully\nName · Status · Time'),
    actions('', ['Return Home', 'Examination History']),
  ]),
  s('ST-34', '/student/exam-result', 'Examination Result', [
    textBlock('Examination\nObtained / Total marks\nPercentage · Status'),
    stats('Result', ['Correct', 'Incorrect', 'Unanswered', 'Time', 'Rank']),
    actions('', ['Leaderboard', 'Review Answers', 'Home']),
  ]),
  s('ST-35', '/student/exam-review', 'Examination Answer Review', [
    tabs('Filter', ['All', 'Correct', 'Incorrect', 'Unanswered']),
    listBlock('Questions', [
      'Question · Student answer · Correct answer · Explanation',
    ]),
  ]),
  s('ST-36', '/student/leaderboard', 'Test Leaderboard', [
    textBlock('Examination · Participants · Date'),
    gridBlock('Podium', ['Rank 2', 'Rank 1', 'Rank 3']),
    listBlock('Ranking', ['Rank · Avatar · Name · Score · Time']),
    textBlock('Personal rank'),
  ]),
  s('ST-37', '/student/profile', 'Student Profile', [
    textBlock('Avatar\nName · Class · Verified email'),
    stats('Summary', ['Questions', 'Accuracy', 'Sets']),
    listBlock('Menu', [
      'Edit Profile',
      'Change Class',
      'Saved Questions',
      'Practice History',
      'Examination History',
      'Achievements',
      'Settings',
      'Help',
      'Logout',
    ]),
  ]),
  s('ST-38', '/student/edit-profile', 'Edit Profile', [
    fields('Profile', ['Full name', 'Display name', 'School name', 'Email']),
    actions('', ['Change Avatar', 'Save Changes']),
  ]),
  s('ST-39', '/student/change-class', 'Change Class', [
    gridBlock('Classes', ['Class 8', 'Class 9', 'Class 10']),
    textBlock('Previous progress will be preserved.'),
    actions('', ['Confirm Class Change']),
  ]),
  s('ST-40', '/student/settings', 'Application Settings', [
    tabs('Appearance', ['Light', 'Dark', 'System']),
    tabs('Language', ['Hindi', 'English']),
    toggles('Preferences', [
      'Reduced motion',
      'Sound',
      'Vibration',
      'Reminders',
    ]),
    listBlock('Account and app', [
      'Font size',
      'Password / email',
      'Privacy',
      'Cache',
      'About',
    ]),
  ]),
  s('ST-41', '/student/achievements', 'Achievements', [
    stats('Summary', ['Unlocked', 'Locked']),
    gridBlock('Badges', [
      'First Step',
      'Quick Learner',
      'Knowledge Builder',
      'Practice Champion',
      'Chapter Master',
      'Subject Explorer',
      'Consistent Learner',
      'Exam Starter',
      'Top Performer',
    ]),
  ]),
  s('ST-42', '/student/help', 'Help and Support', [
    fields('Search', ['Search FAQs']),
    listBlock('FAQs', [
      'Login',
      'Practice',
      'Test codes',
      'Internet',
      'Results',
      'Updates',
    ]),
    fields('Support request', [
      'Category',
      'Description',
      'Question / Test ID',
    ]),
    actions('', ['Submit Request']),
  ]),
  s('ST-43', '/student/delete-account', 'Account Deletion', [
    textBlock('Data deletion and retention information'),
    fields('Confirm identity', ['Password']),
    toggles('Confirmation', ['I understand this action']),
    actions('', ['Delete Account']),
  ]),
];

final adminScreens = <ScreenSpec>[
  s(
    'AD-01',
    '/admin/login',
    'Teacher Login',
    [
      textBlock('Vision Class Admin'),
      fields('Login details', ['Email', 'Password']),
      actions('', ['Forgot Password', 'Login']),
    ],
    next: '/admin/dashboard',
    label: 'Login',
  ),
  s(
    'AD-02',
    '/admin/dashboard',
    'Admin Dashboard',
    [
      stats('Summary', ['Total Tests', 'Active', 'Completed', 'Participants']),
      actions('', ['Create New Test']),
      listBlock('Recent tests', [
        'Name · Class · Questions · Participants · Status',
      ]),
    ],
    next: '/admin/test-basic',
    label: 'Create New Test',
  ),
  s('AD-03', '/admin/test-basic', 'Basic Test Information', [
    textBlock('Basic · Content · Questions · Settings · Preview'),
    fields('Test', ['Test name', 'Description', 'Class']),
  ], next: '/admin/subjects'),
  s('AD-04', '/admin/subjects', 'Subject Selection', [
    gridBlock('Subjects', [
      'Mathematics',
      'Science',
      'Social Science',
      'Hindi',
      'English',
      'Sanskrit',
    ]),
  ], next: '/admin/chapters'),
  s('AD-05', '/admin/chapters', 'Chapter Selection', [
    listBlock('Chapters', [
      'Subject · Chapter checkbox · Available · Quantity',
    ]),
  ], next: '/admin/topics'),
  s('AD-06', '/admin/topics', 'Topic Selection', [
    listBlock('Topics', ['Chapter · Topic · Available · Required']),
    actions('', ['Complete Chapter', 'Selected Topics']),
  ], next: '/admin/allocation'),
  s('AD-07', '/admin/allocation', 'Custom Question Allocation', [
    listBlock('Distribution', [
      'Subject · Chapter / Topic · Available · Required',
    ]),
    stats('Summary', [
      'Questions',
      'Subjects',
      'Chapters',
      'Marks',
      'Duration',
    ]),
  ], next: '/admin/selection-method'),
  s('AD-08', '/admin/selection-method', 'Question Selection Method', [
    actions('Method', ['Automatic Selection', 'Manual Selection']),
    listBlock('Automatic options', [
      'Difficulty',
      'Unique questions',
      'Replacement',
    ]),
  ], next: '/admin/manual-questions'),
  s('AD-09', '/admin/manual-questions', 'Manual Question Selection', [
    fields('Filters', [
      'Class',
      'Subject',
      'Chapter',
      'Topic',
      'Difficulty',
      'Search',
    ]),
    listBlock('Questions', ['Checkbox · ID · Difficulty · Question · Options']),
    stats('Selection', ['Selected', 'Required']),
  ], next: '/admin/selected-review'),
  s('AD-10', '/admin/selected-review', 'Selected Question Review', [
    stats('Distribution', ['Total', 'Subjects', 'Chapters']),
    listBlock('Questions', ['Number · Question · Remove · Replace · Reorder']),
  ], next: '/admin/exam-settings'),
  s('AD-11', '/admin/exam-settings', 'Examination Settings', [
    fields('Scoring and time', [
      'Duration',
      'Marks',
      'Negative marks',
      'Pass %',
      'Attempts',
      'Start',
      'End',
    ]),
    toggles('Options', [
      'Negative marking',
      'Question shuffle',
      'Option shuffle',
      'Immediate result',
      'Answer review',
      'Leaderboard',
      'Visibility',
    ]),
  ], next: '/admin/test-code'),
  s('AD-12', '/admin/test-code', 'Test Code Generation', [
    fields('Entry code', ['Generated or custom code']),
    actions('', ['Copy', 'Regenerate']),
  ], next: '/admin/test-preview'),
  s(
    'AD-13',
    '/admin/test-preview',
    'Final Test Preview',
    [
      stats('Summary', ['Name', 'Class', 'Questions', 'Marks', 'Duration']),
      listBlock('Distribution', ['Subject · Chapter · Topic · Quantity']),
      listBlock('Paper', ['Number · Question · Options · Answer']),
    ],
    next: '/admin/test-success',
    label: 'Create Examination',
  ),
  s('AD-14', '/admin/test-success', 'Test Creation Success', [
    textBlock('Examination Created Successfully\nName · Code · Hidden'),
    actions('', ['Copy Code', 'Manage', 'Dashboard']),
  ]),
  s('AD-15', '/admin/tests', 'My Tests', [
    fields('Search', ['Search tests']),
    tabs('Status', [
      'All',
      'Draft',
      'Hidden',
      'Visible',
      'Active',
      'Closed',
      'Published',
    ]),
    listBlock('Tests', [
      'Name · Class · Questions · Duration · Participants · Status',
    ]),
  ]),
  s('AD-16', '/admin/test-details', 'Test Details', [
    stats('Summary', ['Class', 'Marks', 'Questions', 'Duration', 'Status']),
    textBlock('Copyable test code'),
    listBlock('Details', [
      'Settings',
      'Questions',
      'Distribution',
      'Participants',
    ]),
    actions('', ['Edit Draft', 'Duplicate', 'Live Control']),
  ]),
  s('AD-17', '/admin/live-control', 'Live Test Control', [
    textBlock('Name · Status · Code'),
    toggles('Availability', ['Visible', 'Active']),
    actions('Lifecycle', [
      'Hide',
      'Stop Entries',
      'Close',
      'Evaluate',
      'Publish Results',
      'Publish Leaderboard',
    ]),
    stats('Participants', ['Joined', 'In Progress', 'Submitted', 'Expired']),
    listBlock('Students', ['Student · Attempt · Start · Submission']),
  ]),
  s('AD-18', '/admin/results', 'Examination Results Dashboard', [
    stats('Results', ['Participants', 'Average', 'Highest', 'Pass %']),
    textBlock('Score distribution chart placeholder'),
    listBlock('Analysis', ['Chapter · Accuracy', 'Topic · Accuracy']),
  ]),
  s('AD-19', '/admin/student-results', 'Student Result List', [
    fields('Filters', ['Search', 'Score range', 'Status']),
    listBlock('Results', [
      'Student · Score · Correct · Incorrect · Unanswered · Time · Rank',
    ]),
  ]),
  s('AD-20', '/admin/student-result', 'Individual Student Result', [
    textBlock('Avatar · Name · Class · Examination'),
    stats('Result', ['Marks', 'Accuracy', 'Rank', 'Time']),
    listBlock('Responses', ['Question · Selected · Correct · Status']),
  ]),
  s('AD-21', '/admin/leaderboard', 'Leaderboard Management', [
    textBlock('Examination · Publication status'),
    gridBlock('Top three', ['Rank 2', 'Rank 1', 'Rank 3']),
    listBlock('Ranking', ['Rank · Student · Score · Correct · Time']),
    actions('', ['Publish', 'Hide']),
  ]),
  s('AD-22', '/admin/question-bank', 'Read-only Question Bank', [
    fields('Filters', [
      'Class',
      'Subject',
      'Chapter',
      'Topic',
      'Difficulty',
      'Question ID',
    ]),
    listBlock('Questions', ['ID · Preview · Topic · Difficulty · View']),
  ]),
  s('AD-23', '/admin/question-preview', 'Question Details Preview', [
    textBlock(
      'ID · Class · Subject · Chapter · Topic · Difficulty\nQuestion / image',
    ),
    listBlock('Options', ['A. Option', 'B. Option', 'C. Option', 'D. Option']),
    textBlock('Correct answer\nExplanation\nContent version'),
  ]),
  s('AD-24', '/admin/profile', 'Teacher Profile', [
    textBlock('Avatar · Name · Verified email'),
    fields('Profile', ['Display name', 'School']),
    stats('Activity', ['Created Tests', 'Active Tests', 'Participants']),
    actions('', ['Save', 'Logout']),
  ]),
  s('AD-25', '/admin/settings', 'Admin Settings', [
    tabs('Appearance', ['Light', 'Dark', 'System']),
    tabs('Language', ['Hindi', 'English']),
    toggles('Preferences', [
      'Reduced motion',
      'Result notifications',
      'Test notifications',
    ]),
    listBlock('Account', ['Change Password', 'Privacy', 'About']),
  ]),
  s('AD-26', '/admin/password-reset', 'Teacher Password Reset', [
    fields('Reset password', ['Teacher email']),
    actions('', ['Send Reset Link']),
  ]),
];

final allScreens = <ScreenSpec>[
  ...studentScreens,
  ...adminScreens,
].where((screen) {
  final route = screen.route;
  return !route.contains('/exam') &&
      !route.contains('/test') &&
      !route.contains('/leaderboard');
}).toList();
