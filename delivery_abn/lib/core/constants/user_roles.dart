enum UserRole {
  adminManager('admin_manager'),
  generalDistributor('general_distributor'),
  regionalManager('regional_manager'),
  workshopManager('workshop_manager'),
  deliveryWorker('delivery_worker');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String? role) {
    if (role == null) return deliveryWorker;
    switch (role.toLowerCase()) {
      case 'admin_manager':
        return adminManager;
      case 'general_distributor':
        return generalDistributor;
      case 'regional_manager':
        return regionalManager;
      case 'workshop_manager':
        return workshopManager;
      case 'delivery_worker':
        return deliveryWorker;
      default:
        return deliveryWorker;
    }
  }

  String get displayName {
    switch (this) {
      case adminManager:
        return 'Admin Manager';
      case generalDistributor:
        return 'General Distributor';
      case regionalManager:
        return 'Regional Manager';
      case workshopManager:
        return 'Workshop Manager';
      case deliveryWorker:
        return 'Delivery Worker';
    }
  }
}






