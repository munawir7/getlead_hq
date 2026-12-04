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
  static const String companyTag = "Your team's command center";


  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String logout = 'Logout';
  static const String logoutConfirm = 'Are you sure you want to logout?';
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
  static const String insecureConnection = 'Secure connection failed. Please check your network and try again.';
  static const String somethingWentWrong = 'Something went wrong on this screen. Please go back and try again.';
  static const String storageError = 'Could not save your login on this phone. Please try again.';
  static const String sessionExpired = 'Your session has expired. Please sign in again.';
  static const String invalidCredentials = 'Invalid mobile number or PIN.';


  static const String retry = 'Retry';
  static const String myTasks = 'My Tasks';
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
  static const String sampleDataBanner =
      'Profile shows sample data until its API is connected.';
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

  // Change Password (= change login PIN, like the web)
  static const String changePassword = 'Change Password';
  static const String newPinLabel = 'New PIN (4 digits)';
  static const String confirmPinLabel = 'Confirm New PIN';
  static const String pinHelp = 'Your login PIN must be exactly 4 digits.';
  static const String pinHint = '••••';
  static const String updatePin = 'Update PIN';
  static const String pinUpdated = 'PIN updated. Use the new PIN next time you sign in.';
  static const String pinMustBeFourDigits = 'Your login PIN must be exactly 4 digits.';
  static const String pinsDoNotMatch = 'The two PINs do not match.';
  static const String pinUpdateFailed = 'Could not update the PIN. Please try again.';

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
  static const String noLeaveRequests = 'No data available in table';

  // Cancel leave (same texts as the web popup)
  static const String keep = 'Keep';
  static const String cancelLeaveTitle = 'Cancel Leave Request';
  static const String cancelRequest = 'Cancel Request';
  static const String cannotBeUndone = 'This cannot be undone.';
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
  static const String viewReports = 'View Reports';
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
  static const String clearAll = 'Clear all';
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
  static const String assignmentHistory = 'Assignment History';

  static const String repairHistory = 'Repair History';
  static const String checkupHistory = 'Checkup History';
  static const String noAssignments = 'Never assigned';
  static const String noRepairs = 'No repairs logged';
  static const String noCheckups = 'No checkups recorded';
  static const String current = 'current';
  static String everyDays(int days) => '$days days';
  static String oldAge(String age) => '$age old';


  static const String mobileRequired = 'Mobile number is required';
  static const String mobileInvalid = 'Enter a valid 10-digit mobile number';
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
  static const String reportReminderBody = "You checked in today but haven't submitted your daily report yet.";
  static const String reportReminderChannel = 'Daily report reminder';
  static const String reportReminderChannelDescription =
      'Reminds you to submit your daily report on days you checked in.';

  // Task search results
  static String searchResultCount(int count, String query) =>
      count == 1 ? '1 task matches "$query"' : '$count tasks match "$query"';
  static String noSearchResults(String query) => 'No tasks match "$query"';
  static const String noSearchResultsHint = 'Check the spelling or try another word.';
}
