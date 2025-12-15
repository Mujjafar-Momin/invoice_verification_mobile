import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class ManualTrayScanController extends GetxController {
  /// Booleans
  final isLoading = false.obs;
  final isNewTray = false.obs;

  /// Keys
  late GlobalKey qrKey;

  /// Controllers
  QRViewController? controller;

  /// Variables
  Barcode? result;
  final manualTrayController = TextEditingController();
  ResRackMaster? resRackMaster;
  String invoiceId = '';
  final repository = InvoiceService();

  /// Lifecycle
  @override
  void onInit() {
    super.onInit();
    qrKey = GlobalKey(debugLabel: 'QR');
    final args = Get.arguments;
    if (args is Map && args['rack_data'] is ResRackMaster && args['rack_data'] != null) {
      resRackMaster = args['rack_data'] as ResRackMaster;
    }
    if (args is Map && args['tray_data'] is Map && args['tray_data'] != null) {
      final trayData = args['tray_data'] as Map;
      if (trayData['invoice_id'] is String && (trayData['invoice_id'] as String).isNotEmpty) {
        invoiceId = trayData['invoice_id'] as String;
        isNewTray.value = trayData['is_new_tray'] as bool? ?? false;
      }
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (result != null) return;
      AppToast.show(message: 'QR scanned successfully. Please continue.', type: ToastType.success);
      result = scanData;
      final raw = result?.code ?? '{}';
      final decoded = jsonDecode(raw.replaceAll("'", '"'));
      String trayNumber = decoded['tray_no'] ?? '';
      manualTrayController.text = trayNumber;
      update();
      AppLogger.print('result-->${result?.code}');
    });
  }

  Future<void> continueManualTray() async {
    String trayNumber = manualTrayController.text.trim();
    if (trayNumber.isEmpty) {
      AppToast.show(message: 'Please enter tray number or Scan Tray', type: ToastType.error);
      return;
    }
    AppLogger.print('tray number-->$trayNumber');
    try {
      isLoading(true);
      update();
      final response = await RackingService().getInvoiceIdByTray(trayNumber);
      if (response.invoiceId.isNotEmpty) {
        final invoice = ResInvoice.empty();
        invoice.id = response.invoiceId;
        Get.back();
        AppRoutingUtils.toInvoiceDetailsScreen({'invoice': invoice, "rack_data": resRackMaster});
      } else {
        final arguments = {'tray_no': trayNumber};
        Get.back();
        AppRoutingUtils.toInvoiceListScreen(arguments: arguments);
      }
    } catch (e, s) {
      AppLogger.print('continueManualTray-->$e $s');
    } finally {
      isLoading(false);
      update();
    }
  }

  /// attachTrayWithInvoice () : attaches a tray to the given invoice if trayNo is not empty
  Future<void> attachTrayWithInvoice() async {
    try {
      String trayNo = manualTrayController.text.trim();
      if (trayNo.isEmpty) {
        AppToast.show(message: 'Please enter tray number or Scan Tray', type: ToastType.error);
        return;
      }
      if (invoiceId.isEmpty) {
        AppToast.show(message: 'Invalid invoice data', type: ToastType.error);
        return;
      }
      isLoading(true);
      update();
      final response = await repository.attachTrayWithInvoice(invoiceId: invoiceId, trayNo: trayNo);
      if ((response.status ?? '') == 'success') {
        Get.back();
        AppToast.show(message: response.message ?? 'Tray attached successfully to Invoice.', type: ToastType.success);
      } else {
        AppToast.show(message: response.message ?? 'Failed to attach tray to Invoice.', type: ToastType.error);
      }
    } catch (e, s) {
      AppLogger.print('attachTrayWithInvoice-->$e $s');
    } finally {
      isLoading(false);
      update();
    }
  }
}
