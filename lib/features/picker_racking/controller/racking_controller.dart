import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class RackingController extends GetxController {
  /// Booleans
  final isLoading = false.obs;
  final isLoadingMore = false.obs;

  /// Variables
  int page = 1;
  final scrollController = ScrollController();
  ResBaseRackMaster resBaseRackMaster = ResBaseRackMaster.empty();
  List<ResRackMaster> rackList = [];

  /// Classes
  final repository = RackingService();

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
    initPagination();
  }

  @override
  void onClose() {
    // TODO: implement onClose
    super.onClose();
  }

  /// initPagination () : initializes pagination by adding a listener to the scroll controller
  Future<void> initPagination() async {
    page = 1;
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100) {
        if (isLoadingMore.isFalse && resBaseRackMaster.total > rackList.length) {
          page++;
          getRacks();
        }
      }
    });
    await getRacks();
  }

  /// getInvoices () : fetches the list of invoices from the repository based on the current filters and pagination
  Future getRacks() async {
    try {
      isLoading(true);
      isLoadingMore(true);
      update();
      if (page == 1) {
        rackList.clear();
        update();
      }
      JsonPayLoad queryParams = {'page': page, 'page_size': 20};

      resBaseRackMaster = await repository.getRacks(queryParams);
      rackList.addAll(resBaseRackMaster.racks);
      update();
    } catch (e, s) {
      AppLogger.print('getRacks-->$e $s');
    } finally {
      isLoading(false);
      isLoadingMore(false);
      update();
    }
  }
}
