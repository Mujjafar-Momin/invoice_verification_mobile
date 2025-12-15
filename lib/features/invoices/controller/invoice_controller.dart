import 'package:get/get_rx/src/rx_workers/utils/debouncer.dart';
import 'package:invoice_verification_mobile/packages.dart' hide DateUtils;
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoiceController extends GetxController {
  /// Booleans
  final isLoading = false.obs;
  final isLoadingMore = false.obs;

  bool get isFilterApplied => selectedPriority != null || isVerifiedStatus.isNotEmpty;

  /// Controllers
  final searchController = TextEditingController();
  final scrollController = ScrollController();

  /// Lists
  List<ResInvoice> invoiceList = [];
  List<InvoicePriority> priorityList = InvoicePriority.values;
  InvoicePriority? selectedPriority;
  String isVerifiedStatus = '';

  List<MasterFilter> filtersList = [
    MasterFilter(
      name: "Status",
      value: 'status',
      filters: [
        Filter(name: "Verified", value: 'verified', isSelected: false),
        Filter(name: "Un-verified", value: 'un_verified', isSelected: true),
      ],
    ),
    MasterFilter(
      name: "Priority",
      value: 'priority',
      filters: [
        Filter(
          name: InvoicePriority.high.name.capitalizeFirst ?? '',
          value: InvoicePriority.high.value.toString(),
          isSelected: false,
        ),
        Filter(
          name: InvoicePriority.medium.name.capitalizeFirst ?? '',
          value: InvoicePriority.medium.value.toString(),
          isSelected: false,
        ),
        Filter(
          name: InvoicePriority.low.name.capitalizeFirst ?? '',
          value: InvoicePriority.low.value.toString(),
          isSelected: false,
        ),
      ],
    ),
  ];

  /// Variables
  final repository = InvoiceService();
  ResInvoiceMaster resInvoiceMaster = ResInvoiceMaster.empty();
  int page = 1;
  final _deBouncer = Debouncer(delay: const Duration(milliseconds: 500));
  String trayNo = '';
  DateTime? fromDate;
  DateTime? toDate;

  bool get isDateFilterApplied => fromDate != null && toDate != null;

  /// Lifecycle
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    trayNo = '';
    if (args is Map && args['tray_no'] is String) {
      trayNo = args['tray_no'] as String;
      AppLogger.print('InvoiceController trayNo-->$trayNo');
    }
  }

  @override
  void onReady() {
    super.onReady();
    initPagination();
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// Methods

  /// setPriorityFilter () : sets the selected priority filter and updates the UI
  void setPriorityFilter(InvoicePriority priority) {
    selectedPriority = priority;
    update();
  }

  /// resetPriority () : resets the selected priority filter and fetches the invoices again
  void resetPriority() {
    selectedPriority = null;
    update();
    page = 1;
    getInvoices();
  }

  /// applyPriorityFilter () : applies the selected priority filter and fetches the invoices again
  void applyPriorityFilter() {
    page = 1;
    getInvoices();
  }

  /// initPagination () : initializes pagination by adding a listener to the scroll controller
  Future<void> initPagination() async {
    page = 1;
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100) {
        if (isLoadingMore.isFalse && resInvoiceMaster.total > invoiceList.length) {
          page++;
          getInvoices();
        }
      }
    });
    await getInvoices();
  }

  /// searchInvoices () : searches invoices based on the text in the search controller
  void searchInvoices() {
    page = 1;
    _deBouncer.call(() {
      getInvoices();
    });
  }

  /// clearSearch () : clears the search text and fetches the invoices again
  void clearSearch() {
    searchController.clear();
    page = 1;
    getInvoices();
  }

  /// API Calls
  void applyDateFilter(DateTime? fromDate, DateTime? toDate) {
    Get.back();
    this.fromDate = fromDate;
    this.toDate = toDate;
    page = 1;
    update();
    getInvoices();
  }

  void applyFilters() {
    final statusFilter = filtersList.firstWhere((element) => element.value == 'status');
    final priorityFilter = filtersList.firstWhere((element) => element.value == 'priority');
    final selectedStatus = statusFilter.selectedFilter;
    final selectedPriorities = priorityFilter.selectedFilter;
    if (selectedStatus != null) {
      isVerifiedStatus = selectedStatus.value;
    } else {
      isVerifiedStatus = '';
    }

    if (selectedPriorities != null && selectedPriorities.value.isNotEmpty) {
      final priorityValue = int.tryParse(selectedPriorities.value);
      if (priorityValue != null) {
        selectedPriority = InvoicePriority.values.firstWhere((element) => element.value == priorityValue);
      }
    } else {
      selectedPriority = null;
    }
    page = 1;
    update();
    getInvoices();
  }

  /// getInvoices () : fetches the list of invoices from the repository based on the current filters and pagination
  Future getInvoices() async {
    try {
      isLoading(true);
      isLoadingMore(true);
      update();
      if (page == 1) {
        invoiceList.clear();
        update();
      }
      JsonPayLoad queryParams = {
        'type': AppState.flowType.name,
        'search': searchController.text.trim(),
        'page': page,
        'page_size': 20,
      };

      if (selectedPriority != null) {
        queryParams['priority'] = selectedPriority!.value;
      }

      if (fromDate != null && toDate != null) {
        queryParams['from_date'] = fromDate?.toDDMMYYDate ?? '';
        queryParams['to_date'] = toDate?.toDDMMYYDate ?? '';
      }

      if (isVerifiedStatus.isNotEmpty) {
        queryParams['is_verified'] = isVerifiedStatus == 'verified' ? true : false;
      }

      resInvoiceMaster = await repository.getInvoices(queryParams);
      invoiceList.addAll(resInvoiceMaster.invoices);
      update();
    } catch (e, s) {
      AppLogger.print('getInvoices-->$e $s');
    } finally {
      isLoading(false);
      isLoadingMore(false);
      update();
    }
  }

  /// attachTrayWithInvoice () : attaches a tray to the given invoice if trayNo is not empty
  Future<void> attachTrayWithInvoice(ResInvoice invoice) async {
    if (trayNo.isEmpty) return;
    final response = await repository.attachTrayWithInvoice(invoiceId: invoice.id, trayNo: trayNo);
    if ((response.status ?? '') == 'success') {
      AppToast.show(message: response.message ?? 'Tray attached successfully to Invoice.', type: ToastType.success);
    } else {
      AppToast.show(message: response.message ?? 'Failed to attach tray to Invoice.', type: ToastType.error);
    }
  }
}
