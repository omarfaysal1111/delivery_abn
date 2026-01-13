class ApiConstants {
  // Base URL - Update this with your actual API base URL
  // Ensure baseUrl ends without a trailing slash
  // static const Sstring baseUrl = 'http://127.0.0.1:8000/api';
  static const String baseUrl = 'https://delivery.abnsandbox.com/public/api';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String getUser = '/auth/user';
  static const String logout = '/auth/logout';

  // Admin Manager endpoints
  static const String adminDashboard = '/admin-manager/dashboard';
  static const String adminMaintenanceRequests =
      '/admin-manager/maintenance-requests';
  static const String adminMaintenanceRequestDetail =
      '/admin-manager/maintenance-requests/{id}';
  static const String adminAssignToCity =
      '/admin-manager/maintenance-requests/{id}/assign-city';
  static const String adminDeliveryOrders = '/admin-manager/delivery-orders';
  static const String adminUsers = '/admin-manager/users';
  static const String adminCities = '/admin-manager/cities';
  static const String adminWorkshops = '/admin-manager/workshops';

  // General Distributor endpoints
  static const String generalDistributorDashboard =
      '/general-distributor/dashboard';
  static const String generalDistributorMaintenanceRequests =
      '/general-distributor/maintenance-requests';
  static const String generalDistributorUnassignedRequests =
      '/general-distributor/maintenance-requests/unassigned';
  static const String generalDistributorMaintenanceRequestDetail =
      '/general-distributor/maintenance-requests/{id}';
  static const String generalDistributorAssignToCity =
      '/general-distributor/maintenance-requests/{id}/assign-city';
  static const String generalDistributorDoneRequests =
      '/general-distributor/maintenance-requests/done';
  static const String generalDistributorCreateDelivery =
      '/general-distributor/maintenance-requests/{id}/create-delivery';
  static const String generalDistributorRegionalManagers =
      '/general-distributor/regional-managers';
  static const String generalDistributorCities = '/general-distributor/cities';
  static const String generalDistributorDeliveryOrders =
      '/general-distributor/delivery-orders';
  static const String generalDistributorAssignOrderToCity =
      '/general-distributor/delivery-orders/{id}/assign-city';

  // Regional Manager endpoints
  static const String regionalManagerDashboard = '/regional-manager/dashboard';
  static const String regionalManagerMaintenanceRequests =
      '/regional-manager/maintenance-requests';
  static const String regionalManagerAssignedRequests =
      '/regional-manager/maintenance-requests/assigned';
  static const String regionalManagerDoneRequests =
      '/regional-manager/maintenance-requests/done';
  static const String regionalManagerMaintenanceRequestDetail =
      '/regional-manager/maintenance-requests/{id}';
  static const String regionalManagerAssignToWorkshop =
      '/regional-manager/maintenance-requests/{id}/assign-workshop';
  static const String regionalManagerCreateDelivery =
      '/regional-manager/maintenance-requests/{id}/create-delivery';
  static const String regionalManagerDeliveryOrders =
      '/regional-manager/delivery-orders';
  static const String regionalManagerAssignToWorker =
      '/regional-manager/delivery-orders/{id}/assign-worker';
  static const String regionalManagerWorkshops = '/regional-manager/workshops';
  static const String regionalManagerDeliveryWorkers =
      '/regional-manager/delivery-workers';
  static const String regionalManagerWorkers = '/regional-manager/workers';
  static const String regionalManagerWorkerLocation =
      '/regional-manager/workers/{workerId}/location';
  static const String regionalManagerWorkerAssignments =
      '/regional-manager/workers/{workerId}/assignments';

  // Workshop Manager endpoints
  static const String workshopManagerDashboard = '/workshop-manager/dashboard';
  static const String workshopManagerMaintenanceRequests =
      '/workshop-manager/maintenance-requests';
  static const String workshopManagerMaintenanceRequestDetail =
      '/workshop-manager/maintenance-requests/{id}';
  static const String workshopManagerUpdateStatus =
      '/workshop-manager/maintenance-requests/{id}/status';
  static const String workshopManagerMarkDone =
      '/workshop-manager/maintenance-requests/{id}/done';
  static const String workshopManagerComments =
      '/workshop-manager/maintenance-requests/{id}/comments';
  static const String workshopManagerAddComment =
      '/workshop-manager/maintenance-requests/{id}/comments';

  // Delivery Worker endpoints
  static const String deliveryWorkerOrders = '/delivery-worker/orders';
  static const String deliveryWorkerOrderDetail =
      '/delivery-worker/orders/{id}';
  static const String deliveryWorkerUpdateOrderStatus =
      '/delivery-worker/orders/{id}/status';
  static const String deliveryWorkerUploadPhoto =
      '/delivery-worker/orders/{id}/photo';
  static const String deliveryWorkerGetPhotos =
      '/delivery-worker/orders/{id}/photos';
  static const String deliveryWorkerUpdateLocation =
      '/delivery-worker/location';
  static const String deliveryWorkerGetLocation = '/delivery-worker/location';

  // Headers
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
}
