/// JsonPayLoad type alias for all Json Payloads
typedef JsonPayLoad = Map<String, dynamic>;

///  FlavourType enums : it is enum for environment type
enum FlavourType { dev, stage, prod }

/// ToastType enum which represents the different types of toasts that can be used in the application.
enum ToastType { general, success, warning, error }

/// ImageType enum which represents the different types of images that can be used in the application.
enum ImageType { icon, asset, network, svg, file, bytes }

/// Invoice Priority enum which represents the different priorities of an invoice.
enum InvoicePriority { low, medium, high }

/// ScanStatus enum which represents the different scan statuses.
enum ScanStatus { autoFallback, autoConfirm, success, manual, autoMulti, defaultStatus }

/// FlowType enum which represents the different flow types in the application.
enum FlowType { picker, checker, packer, idle }
