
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
  static const String sessionExpired = 'Your session has expired. Please sign in again.';
  static const String invalidCredentials = 'Invalid mobile number or PIN.';


  static const String retry = 'Retry';
  static const String myTasks = 'My Tasks';
  static const String addTask = 'Add task';
  static String taskCount(int count) => '$count ${count == 1 ? 'task' : 'tasks'}';
  static const String back = 'Back';
  static const String next = 'Next';
  static const String skip = 'Skip';
  static const String submit = 'Submit';
  static const String edit = 'Edit';
  static const String continueLabel = 'Continue';
  static const String typeHere = 'Type here...';

  // Daily report
  static const String dailyReport = 'Daily Report';
  static const String reportDate = 'Report Date';
  static const String recentReports = 'Recent Reports';
  static const String noRecentReports = 'No reports in the last 7 days.';
  static const String newReport = 'New report';
  static const String editReport = 'Edit report';
  static const String reportStepTasks = 'Key tasks completed today?';
  static const String reportStepDecisions = 'Key decisions made?';
  static const String reportStepNotes = 'Notes?';
  static const String reportTasksRequired = 'Please enter your key tasks';
  static const String reportSubmitted = 'Report submitted';
  static const String reportUpdated = 'Report updated';
  static const String reportSubmitFailed = 'Could not submit report. Please try again.';
  static String stepOf(int step, int total) => 'Step $step of $total';

  // Staff section
  static const String hrManagement = 'HR MANAGEMENT';
  static const String staffSection = 'Staff Section';
  static const String staffSubtitle = 'Your personal attendance, leave and activity overview';
  static const String sampleDataBanner = 'Sample data – the HR API is not connected yet.';
  static const String dashboard = 'Dashboard';
  static const String attendance = 'Attendance';
  static const String leave = 'Leave';
  static const String profile = 'Profile';

  static const String employeeId = 'Employee ID';
  static const String department = 'Department';
  static const String location = 'Location';
  static const String joined = 'Joined';
  static const String contactInformation = 'Contact Information';
  static const String emailAddress = 'Email Address';
  static const String phoneNumber = 'Phone Number';
  static const String personalInformation = 'Personal Information';
  static const String fullName = 'Full Name';
  static const String dateOfBirth = 'Date of Birth';
  static const String gender = 'Gender';
  static const String maritalStatus = 'Marital Status';
  static const String dateOfJoining = 'Date of Joining';
  static const String workLocation = 'Work Location';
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
  static const String noMatchingRequests = 'No matching records found';
  static const String leaveType = 'Leave type';
  static const String fromDate = 'From date';
  static const String toDate = 'To date';
  static const String reason = 'Reason';
  static const String reasonHint = 'Why do you need leave?';
  static const String selectDate = 'Select date';
  static const String submitRequest = 'Submit Request';
  static const String leaveApplied = 'Leave request submitted';
  static const String leaveApplyFailed = 'Could not submit leave request. Please try again.';
  static const String fromDateRequired = 'Please select the from date';
  static const String toDateRequired = 'Please select the to date';
  static const String toBeforeFrom = 'To date cannot be before from date';
  static const String reasonRequired = 'Please enter a reason';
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
  static const String assetManagement = 'Asset Management';
  static const String assets = 'Assets';
  static const String assetSampleBanner = 'Sample data – the Assets API is not connected yet.';
  static const String viewAll = 'View All';
  static const String totalAssets = 'Total Assets';
  static const String activeValue = 'Active Value';
  static const String inRepair = 'In Repair';
  static const String warrantyAlerts = 'Warranty Alerts';
  static const String acrossAllCategories = 'Across all categories';
  static const String expiredWarranties = 'Expired warranties';
  static const String assetsByType = 'Assets by Type';
  static const String statusBreakdown = 'Status Breakdown';
  static const String myAssets = 'My Assets';
  static const String noAssetsAssigned = 'No assets assigned to you';
  static const String searchAssets = 'Search by name, brand, serial, tag…';
  static const String allTypes = 'All Types';
  static const String allStatus = 'All Status';
  static const String allOwners = 'All Owners';
  static const String clear = 'Clear';
  static const String clearAll = 'Clear all';
  static const String noAssetsFound = 'No assets match your search.';
  static const String unassigned = 'Unassigned';
  static const String assetActive = 'Active';
  static const String assetInRepair = 'In repair';
  static const String assetMaintenance = 'Maintenance';
  static const String assetRetired = 'Retired';
  static const String tag = 'Tag';
  static const String type = 'Type';
  static const String brand = 'Brand';
  static const String serialNumber = 'Serial number';
  static const String owner = 'Owner';
  static const String purchaseDate = 'Purchase date';
  static const String purchaseValue = 'Purchase value';
  static const String warrantyUntil = 'Warranty until';
  static const String status = 'Status';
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
  static const String noQrMapped = 'No QR mapped';
  static const String mapQrCode = 'Map a QR code';
  static const String qrMapped = 'QR mapped';
  static String everyDays(int days) => '$days days';
  static String oldAge(String age) => '$age old';

  // QR
  static const String scanQr = 'Scan QR';
  static const String qrLabels = 'QR Labels';
  static const String mapQr = 'Map QR';
  static const String mapQrTitle = 'Map QR to Assets';
  static const String noMappings = 'No mappings yet';
  static const String scanAndMap = 'Scan & Map';
  static const String scanHint = 'Point the camera at an asset QR label';
  static const String torch = 'Torch';
  static const String cameraPermissionNeeded =
      'Camera access is needed to scan QR labels. Please allow it in your phone settings.';
  static const String cameraUnavailable = 'The camera could not be started.';
  static const String notAGetleadLabel = 'This is not a Getlead asset QR label.';
  static const String allLabels = 'All labels';
  static const String labelSmall = 'Small (3cm)';
  static const String labelMedium = 'Medium (4cm)';
  static const String labelLarge = 'Large (5cm)';
  static const String mapped = 'Mapped';
  static const String unmapped = 'Not mapped';
  static const String mapToAsset = 'Map to an asset';
  static const String openAsset = 'Open asset';
  static const String chooseAsset = 'Choose asset';
  static String qrCodesCount(int n) => '$n codes';
  static String labelNotMapped(String code) => '$code is not mapped to any asset yet.';
  static String qrMappedTo(String code, String tag) => '$code mapped to $tag';
  static String assetAlreadyHasQr(String code) => 'This asset already has QR label $code.';
  static String unknownLabel(String code) => '$code is not one of the printed labels.';
  static String labelAlreadyMapped(String code, String tag) => '$code is already mapped to $tag.';
  static String assetCount(int n) => '$n ${n == 1 ? 'asset' : 'assets'}';
  /// "Active: 137 (95.1%)"
  static String statusShare(String label, int count, double percent) =>
      '$label: $count (${percent.toStringAsFixed(1)}%)';
  static String topN(int n) => 'Top $n';
  static String statusCount(int n) => '$n ${n == 1 ? 'status' : 'statuses'}';
  static String activeCount(int n) => '$n active';
  static String repairCosts(String amount) => '$amount repair costs';
  static String showingRange(int shown, int total) => 'Showing $shown of $total';

  static const String mobileRequired = 'Mobile number is required';
  static const String mobileInvalid = 'Enter a valid 10-digit mobile number';
  static const String pinRequired = 'PIN is required';
  static const String pinInvalid = 'Enter your 4-digit PIN';


}