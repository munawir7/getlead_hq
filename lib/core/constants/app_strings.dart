abstract final class AppStrings {
  static const String appName = 'Getlead HQ';
  static const String appNameFirst = 'Getlead ';
  static const String appNameSecond = 'HQ';
  static const String tagline = 'Sign in to your workspace';
  static const String mobileLabel = 'MOBILE NUMBER';
  static const String mobilHint = 'Enter your mobile number';
  static const String pinLabel = '4-DIGIT PIN';
  static const String signIn = 'Sign In';
  static const String lastUsed = 'Last used';
  static const String company = 'Getlead Analytics Pvt Ltd';

  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String logout = 'Log out';
  static const String accountMenuTooltip = 'Your account';
  static const String logoutConfirm = 'Are you sure you want to log out?';
  static const String loginFailed = 'Login failed';
  static const String errorTitle = 'Something went wrong';
  static const String unknowError = 'Unexpected error. Please try again.';
  static const String noInternet = 'No internet connection. Please check your network.';
  static const String timeout = 'The server is taking too long. Please try again.';
  static const String serverError = 'Server error. Please try again later.';
  static const String noPermission = "You don't have permission to do this.";
  static const String notFound = 'This item was not found. It may have been removed.';
  static const String checkDetails = 'Please check the details and try again.';
  static const String tooManyRequests = 'Too many attempts. Please wait a moment and try again.';
  static const String insecureConnection =
      'Secure connection failed. Please check your network and try again.';
  static const String somethingWentWrong =
      'Something went wrong on this screen. Please go back and try again.';
  static const String storageError = 'Could not save your login on this phone. Please try again.';
  static const String sessionExpired = 'Your session has expired. Please sign in again.';
  static const String loginFailedTitle = 'Sign in failed';
  static const String loginSuccessTitle = 'Signed in successfully';
  static String welcomeBack(String firstName) =>
      firstName.isEmpty ? 'Welcome to $appName.' : 'Welcome back, $firstName.';
  static const String invalidCredentials = 'Invalid mobile number or PIN.';

  static const String retry = 'Retry';
  static const String myTasks = 'My Tasks';
  static const String myTasksTitle = 'My tasks'; // page title, as on the web
  static const String addTask = 'Add task';
  static String taskCount(int count) => '$count ${count == 1 ? 'task' : 'tasks'}';
  static const String back = 'Back';
  static const String next = 'Next';
  static const String submit = 'Submit';
  static const String view = 'View';
  static const String continueLabel = 'Continue';
  static const String typeHere = 'Type here...';

  // Daily report
  static const String dailyReport = 'Daily Report';
  static const String reportDate = 'Report Date';
  static const String recentReports = 'Recent Reports';
  static const String noRecentReports = 'No reports in the last 7 days.';
  static const String newReport = 'New report';
  static const String discardReportTitle = 'Discard this report?';
  static const String discardReportBody = 'Your answers have not been submitted and will be lost.';
  static const String discard = 'Discard';
  static const String keepEditing = 'Keep editing';
  static const String viewReport = 'Daily Report';
  static const String notAdded = 'Not added';
  static String submittedAt(String time) => 'Submitted at $time';
  static const String addAnotherRow = 'Add another';
  static const String removeRow = 'Remove';
  static const String reportSubmitted = 'Report submitted';
  static const String reportSubmitFailed = 'Could not submit report. Please try again.';
  static String stepOf(int step, int total) => 'Step $step of $total';

  // Staff section
  static const String hrManagement = 'HR MANAGEMENT';
  static const String staffSection = 'Staff Section';
  static const String staffSubtitle = 'Your personal attendance, leave and activity overview';
  static const String sampleDataBanner = 'Profile shows sample data until its API is connected.';
  static const String dashboard = 'Dashboard';
  static const String attendance = 'Attendance';
  static const String leave = 'Leave';
  static const String profile = 'Profile';

  static const String employeeId = 'Employee ID';
  static const String department = 'Department';
  static const String contactInformation = 'Contact Information';
  static const String emailAddress = 'Email Address';
  static const String phoneNumber = 'Phone Number';
  static const String personalInformation = 'Personal Information';
  static const String fullName = 'Full Name';
  static const String dateOfBirth = 'Date of Birth';
  static const String gender = 'Gender';
  static const String dateOfJoining = 'Date of Joining';
  static const String notAvailable = '—';

  // Change PIN (the web calls it "Change Password")
  static const String changePin = 'Change PIN';
  static const String newPinLabel = 'New PIN (4 digits)';
  static const String confirmPinLabel = 'Confirm New PIN';
  static const String pinHelp = 'Your login PIN must be exactly 4 digits.';
  static const String pinHint = '••••';
  static const String updatePin = 'Update PIN';
  static const String pinUpdated = 'PIN updated. Use the new PIN next time you sign in.';
  static const String pinMustBeFourDigits = 'Your login PIN must be exactly 4 digits.';
  static const String pinsDoNotMatch = 'The two PINs do not match.';
  static const String pinUpdateFailed = 'Could not update the PIN. Please try again.';

  // Bottom navigation
  static const String staffTab = 'Staff';

  // Common
  static const String loading = 'Loading';
  static const String search = 'Search';
  static const String clearSearch = 'Clear search';
  static const String status = 'Status';
  static const String priority = 'Priority';
  static const String category = 'Category';
  static const String description = 'Description';
  static const List<String> weekdaysShort = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  // Task status names (board columns, filters, dropdowns)
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In progress';

  /// The status pill on a task card / details spells it like the web pill.
  static const String statusInProgressBadge = 'In Progress';
  static const String statusBlocked = 'Blocked';
  static const String statusDone = 'Done';

  // Task priority names
  static const String priorityUrgent = 'Urgent';
  static const String priorityHigh = 'High';
  static const String priorityNormal = 'Normal';
  static const String priorityLow = 'Low';

  // Task categories
  static const String categorySales = 'Sales';
  static const String categoryDevelopment = 'Development';
  static const String categorySupport = 'Support';
  static const String categoryHr = 'HR';
  static const String categoryFinance = 'Finance';
  static const String categoryOperations = 'Operations';
  static const String categoryOther = 'Other';

  // My Tasks page
  static const String searchTasks = 'Search tasks...';
  static const String overdueTile = 'OVERDUE';
  static const String overdueCaption = 'Past due · clear these first';
  static const String dueTodayTile = 'DUE TODAY';
  static const String dueTodayCaption = 'Closing today';
  static const String inProgressTile = 'IN PROGRESS';
  static const String inProgressCaption = 'Actively being worked';
  static const String completedTile = 'COMPLETED';
  static const String completedCaption = 'Marked done';
  static const String tasksByStatus = 'Tasks by status';
  static const String viewAll = 'View all';
  static String viewAllTasks(int count) => 'View all ${taskCount(count)}';
  static const String noTasksInStatus = 'No tasks here right now.';

  // One status's task screen (Pending, In progress, Blocked, Done)
  static const String pendingTasksTitle = 'Pending tasks';
  static const String inProgressTasksTitle = 'In progress';
  static const String blockedTasksTitle = 'Blocked tasks';
  static const String doneTasksTitle = 'Done tasks';
  static String searchStatusTasks(String status) => 'Search ${status.toLowerCase()} tasks';
  static const String allPriorities = 'All';
  static String noStatusTasks(String status) => 'No ${status.toLowerCase()} tasks';
  static const String noStatusTasksHint = 'Tasks with this status will appear here.';
  static const String noDoneTasksHint = 'Tasks you mark as done will appear here.';
  static const String noFilterResults = 'No tasks match this priority.';

  // Side menu
  static const String openMenu = 'Open menu';
  static const String menuTasksSection = 'TASKS';
  static const String menuAccountSection = 'ACCOUNT';
  static const String myProfile = 'My profile';
  static const String helpSupport = 'Help & support';
  static const String helpSupportMessage =
      'Questions about your tasks, reports, leave or account? '
      'Your manager or admin can help. For more about Getlead, visit our website.';
  static const String websiteLabel = 'Website';
  static const String websiteHost = 'www.getleadcrm.com';
  static const String appVersionLabel = 'App version';
  static const String couldNotOpenLink = 'Could not open the link. Please try again.';
  static String appVersion(String version) => 'Version $version';

  // Create task
  static const String createTaskTitle = 'Create task';
  static const String createTaskButton = 'Create task';
  static const String taskTitleLabel = 'Title *';
  static const String taskTitleHint = 'What needs to be done?';
  static const String taskTitleRequired = 'Title is required';
  static const String taskDescriptionHint = 'Optional details...';
  static const String dueDate = 'Due Date';
  static const String taskCreated = 'Task created';
  static const String taskCreateFailed = 'Could not create task. Please try again.';

  // Task details
  static const String taskDetails = 'Task details';
  static const String overdue = 'Overdue';
  static const String markAsComplete = 'Mark as done';
  static const String details = 'Details';
  static const String dueDateLabel = 'Due date';
  static const String noDueDate = 'No due date';
  static const String createdByLabel = 'Created by';
  static const String createdOnLabel = 'Created on';
  static const String updateTask = 'Update task';
  static const String dueTodayNote = 'Due today';
  static String overdueBy(int days) => 'Overdue by ${dayCount(days)}';

  // Task history sentences ("<name> changed status to Done")
  static String historyStatus(String status) => 'changed status to $status';
  static String historyPriority(String priority) => 'changed priority to $priority';
  static const String historyCreated = 'created the task';
  static const String historyCommented = 'added a comment';

  // Task comments
  static String commentCount(int count) => 'Comments ($count)';
  static const String noCommentsYet = 'No comments yet';
  static const String addCommentHint = 'Add a comment...';
  static const String post = 'Post';
  static const String commentPosted = 'Comment posted';
  static const String commentPostFailed = 'Could not post comment. Please try again.';

  // Task details update message
  static const String taskUpdated = 'Task updated';
  static const String taskUpdateFailed = 'Update failed';
  static const String taskUpdateTryAgain = 'Could not update the task. Please try again.';
  static String statusChangedTo(String status) => 'Status changed to $status';
  static String priorityChangedTo(String priority) => 'Priority changed to $priority';

  static const String leaveManagement = 'Leave Management';
  static const String applyForLeave = 'Apply for Leave';
  static const String totalLeave = 'Total';
  static const String leaveRequests = 'Leave Requests';
  static const String all = 'All';
  static const String pending = 'Pending';
  static const String approved = 'Approved';
  static const String rejected = 'Rejected';
  static const String searchRequests = 'Search requests...';
  static const String show = 'Show';
  static const String previous = 'Previous';
  static const String nextPage = 'Next';
  static const String noLeaveRequests = "You haven't applied for leave yet";

  // Cancel leave (same texts as the web popup)
  static const String keep = 'Keep';
  static const String cancelLeaveTitle = 'Cancel Leave Request';
  static const String cancelRequest = 'Cancel Request';
  static const String cannotBeUndone = 'This cannot be undone.';
  static const String cancelLeaveConfirmStart = 'Are you sure you want to cancel this ';
  static const String cancelLeaveConfirmEnd = ' request? $cannotBeUndone';
  static const String leaveCancelled = 'Leave request cancelled';
  static const String onlyPendingCanBeCancelled = 'Only a pending leave request can be cancelled.';
  static const String noMatchingRequests = 'No matching records found';
  static const String leaveType = 'Leave type';
  static const String fromDate = 'From date';
  static const String toDate = 'To date';
  static const String reasonOptional = 'Reason (optional)';
  static const String reasonHint = 'Why do you need leave?';
  static const String selectDate = 'Select date';
  static const String submitRequest = 'Submit Request';
  static const String leaveApplied = 'Leave request submitted';
  static const String leaveApplyFailed = 'Could not submit leave request. Please try again.';
  static const String fromDateRequired = 'Please select the from date';
  static const String toDateRequired = 'Please select the to date';
  static const String toBeforeFrom = 'To date cannot be before from date';

  /// "Showing 1 to 10 of 23 entries" (web table wording).
  static String showingEntries(int from, int to, int total) =>
      'Showing $from to $to of $total entries';
  static String daysRemaining(int days) => '$days ${days == 1 ? 'day' : 'days'} remaining';
  static String dayCount(int days) => '$days ${days == 1 ? 'day' : 'days'}';
  static String notEnoughLeave(int remaining, String type) =>
      'You only have ${dayCount(remaining)} of $type left';

  // Attendance
  static const String todaysAttendance = "Today's Attendance";
  static const String checkIn = 'Check In';
  static const String checkOut = 'Check Out';
  static const String checkedInAt = 'Checked in at';
  static const String checkedOutAt = 'Checked out at';
  static const String checkOutConfirmTitle = 'Check out now?';
  static const String checkOutConfirmBody = 'You cannot check in again today after checking out.';
  static const String checkedInMessage = 'Checked in';
  static const String checkedOutMessage = 'Checked out';
  static const String alreadyCheckedIn = 'You have already checked in today';
  static const String alreadyCheckedOut = 'You have already checked out today';
  static const String checkInFirst = 'Please check in first';
  static const String workingDays = 'Working Days';
  static const String present = 'Present';
  static const String absent = 'Absent';
  static const String halfDay = 'Half Day';
  static const String totalHours = 'Total Hours';
  static const String attendanceCalendar = 'Attendance Calendar';
  static const String attendanceHistory = 'Attendance History';
  static const String noAttendance = 'No attendance records found';
  static const String inLabel = 'In';
  static const String outLabel = 'Out';
  static const String noTime = '--:--';
  static const String previousMonth = 'Previous month';
  static const String nextMonth = 'Next month';

  // Staff dashboard
  static const String daysPresent = 'Days Present';
  static const String leaveBalance = 'Leave Balance';
  static const String hoursThisMonth = 'Hours This Month';
  static const String pendingRequests = 'Pending Requests';
  static const String quickActions = 'Quick Actions';
  static const String markAttendance = 'Mark Attendance';
  static const String viewAttendance = 'View Attendance';
  static const String workingHours = 'Working Hours';
  static const String hoursAxis = 'Hours';
  static const String leaveDaysAxis = 'Leave Days';
  static String dayLabel(int day) => 'Day $day';

  // Assets
  static const String assets = 'Assets';
  static const String markedByHr = 'Recorded by HR. No check in needed.';
  static const String markedPresentToday = 'Marked present today';
  static const String markedHalfDayToday = 'Marked half day today';
  static const String markedAbsentToday = 'Marked absent today';
  static const String onLeaveToday = 'On leave today';
  static const String assetOverview = 'Asset overview';
  static const String myAssets = 'Assets';
  static const String noAssetsAssigned = 'No assets assigned to you';
  static const String noAssetsAssignedHint =
      'Laptops, phones and other items the company gives you will show here.';
  static const String myAssetsSubtitle = 'Assets assigned to you by the company';
  static const String myAssetsTotal = 'Total';
  static const String myAssetsActive = 'Active';
  static const String myAssetsNeedsCare = 'Needs care';
  static String assignedSince(String date) => 'Since $date';
  static const String assetActive = 'Active';
  static const String assetInRepair = 'In repair';
  static const String assetMaintenance = 'Maintenance';
  static const String assetRetired = 'Retired';
  static const String brand = 'Brand';
  static const String purchaseDate = 'Purchase date';
  static const String remarks = 'Remarks';
  static const String lastCheckup = 'Last checkup';
  // Asset detail
  static const String model = 'Model';
  static const String serialShort = 'Serial #';
  static const String assignedTo = 'Assigned To';
  static const String purchasePrice = 'Purchase Price';
  static const String vendor = 'Vendor';
  static const String age = 'Age';
  static const String warrantyExpiry = 'Warranty Expiry';
  static const String nextCheckup = 'Next Checkup';
  static const String checkupEvery = 'Checkup Every';
  static const String warrantyActive = 'Warranty Active';
  static const String warrantyExpired = 'Warranty Expired';
  static const String notes = 'Notes';

  static String everyDays(int days) => '$days days';
  static String oldAge(String age) => '$age old';

  // Asset details page (sections and alerts)
  static const String assetDetailsTitle = 'Asset details';
  static const String sectionDevice = 'Device';
  static const String sectionAssignment = 'Assignment';
  static const String sectionPurchase = 'Purchase & warranty';
  static const String sectionMaintenance = 'Maintenance';
  static const String serialNumber = 'Serial number';
  static const String assetTag = 'Asset tag';
  static const String assetAssignedTo = 'Assigned to';
  static const String assignedSinceLabel = 'Assigned since';
  static const String assetPurchasePrice = 'Price';
  static const String warrantyUntil = 'Warranty until';
  static const String assetNextCheckup = 'Next checkup';
  static const String assetCheckupEvery = 'Checkup every';
  static String copyValue(String label) => 'Copy ${label.toLowerCase()}';
  static String copied(String label) => '$label copied';
  static String checkupOverdue(int days) =>
      'Checkup overdue by $days ${days == 1 ? 'day' : 'days'}';
  static const String checkupDueToday = 'Checkup due today';
  static String checkupDueIn(int days) => 'Checkup due in $days ${days == 1 ? 'day' : 'days'}';
  static const String warrantyHasExpired = 'Warranty has expired';
  static String warrantyEndsIn(int days) => 'Warranty ends in $days ${days == 1 ? 'day' : 'days'}';
  static const String assetAlertHint = 'Please contact the admin team if action is needed.';

  static const String mobileRequired = 'Mobile number is required';
  static const String mobileInvalid = 'Enter a valid 10-digit mobile number';
  static String mobileInvalidFor(int min, int max) => min == max
      ? 'Enter a valid $min-digit mobile number'
      : 'Enter a valid $min to $max digit mobile number';
  static const String selectCountry = 'Select country';
  static const String searchCountry = 'Search country or code';
  static const String noCountryFound = 'No country found';
  static const String countryCodeTooltip = 'Change country code';
  static const String pinRequired = 'PIN is required';
  static const String pinInvalid = 'Enter your 4-digit PIN';

  // Task history
  static const String history = 'History';
  static const String noHistoryYet = 'No history yet';
  static const String showLessHistory = 'Show less';
  static String viewAllHistory(int count) => 'View all history ($count)';

  // Offline banner
  static const String offlineBanner = "You're offline. Showing the last loaded data.";
  static const String backOnline = 'Back online';

  // Daily report reminder (notification)
  static const String reportReminderTitle = 'Daily report pending';
  static const String reportReminderBodyShort =
      "You checked in today but haven't submitted your daily report yet.";

  /// Used when the reminder goes off before the portal closes at 6:30 PM.
  static const String reportReminderBody =
      '$reportReminderBodyShort\n'
      'The portal will not accept submissions after 6:30 PM.';

  // Reminder time setting (bell in the top bar)
  static String reminderTooltip(String time) => 'Report reminder: $time';
  static const String reminderSheetTitle = 'Reminder time';
  static const String reminderSheetSubtitle =
      "You'll be reminded at this time if today's report isn't submitted. Up to 6:30 PM.";
  static const String reminderQuickPicks = 'Quick picks';
  static const String save = 'Save';
  static const String reminderTooLate =
      'Choose a time up to 6:30 PM. The portal stops accepting reports after that.';
  static String reminderSetTo(String time) => 'Reminder set for $time';

  // Daily report date window (last 7 days)
  static const String reportDateWindowHint = 'Select a date (last 7 days)';
  static const String reportDateOutOfWindow =
      'Reports can only be submitted for the last 7 days. The date was reset to today.';

  static const String reportReminderChannel = 'Daily report reminder';
  static const String reportReminderChannelDescription =
      'Reminds you to submit your daily report on days you checked in.';

  // Push notifications (Firebase)
  static const String pushChannelName = 'Getlead HQ updates';
  static const String pushChannelDescription =
      'Tasks, comments, leave and other updates from Getlead HQ.';

  // Task search results
  static String searchResultCount(int count, String query) =>
      count == 1 ? '1 task matches "$query"' : '$count tasks match "$query"';
  static String noSearchResults(String query) => 'No tasks match "$query"';
  static const String noTasksYet = 'No tasks yet';
  static const String noTasksYetHint =
      'Tasks assigned to you will show here. You can also add one yourself.';
  static const String noSearchResultsHint = 'Check the spelling or try another word.';

  // Task filter results ("Showing 3 of 12 tasks")
  static String filterResultCount(int shown, int total) => 'Showing $shown of ${taskCount(total)}';
}
