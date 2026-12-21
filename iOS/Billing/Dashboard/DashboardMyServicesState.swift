enum DashboardMyServicesState: Equatable {
    case loading, testAccess, empty
    case loaded([String])
}
