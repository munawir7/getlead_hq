/// Roles that see admin-only options (for example the "All Owners" filter
/// on Assets). The login reply gives the role as text, like
/// `junior_flutter_developer`; the exact admin value still has to be
/// confirmed with the backend, so the usual spellings are accepted.
const Set<String> _adminRoles = {'admin', 'super_admin', 'superadmin'};

bool isAdminRole(String? role) => _adminRoles.contains(role?.trim().toLowerCase());
